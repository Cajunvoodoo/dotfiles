{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE NamedFieldPuns #-}
{-# LANGUAGE NoFieldSelectors #-}

module Autostart (autostart, autostartManageHook) where

import Control.Monad (filterM, forM, unless)
import Data.Bifunctor (first)
import Data.Char (isSpace)
import Data.List (dropWhileEnd, find)
import Data.Maybe (listToMaybe)
import Data.Time.Clock.POSIX (getPOSIXTime)
import Data.Void (Void)
import System.Directory (XdgDirectory (XdgConfig), getXdgDirectory)
import System.IO (hPutStrLn, stderr)
import System.Posix.Signals (nullSignal, signalProcess)
import System.Posix.Types (ProcessID)
import Text.Megaparsec
import Text.Megaparsec.Char
import XMonad
import XMonad.Hooks.ManageHelpers (pid)
import XMonad.Util.Process (getPPIDChain)

import qualified Control.Exception as E
import qualified Text.Megaparsec.Char.Lexer as L
import qualified XMonad.Util.ExtensibleState as XS

-- | The phase a 'Launch' can be in prior to completion.
data LaunchPhase
  = -- | This launch is waiting for its first window to appear. Moving that
    -- window completes the launch. The launch is also dropped if its process
    -- exits before any window appears.
    WaitingForWindow
  | -- | Every window spawned until the specified deadline (in POSIX time) will
    -- be moved. The launch completes at the deadline.
    WatchingSpawns Double
  deriving (Read, Show)

-- | A program started by 'autostart'.
data Launch = Launch
  { processId :: ProcessID
  -- ^ The PID of the spawned process.
  , workspace :: WorkspaceId
  -- ^ The workspace its windows go to.
  , windowClass :: Maybe String
  -- ^ The window class its windows have, if given in the config.
  , phase :: LaunchPhase
  -- ^ Where the launch is in its life.
  }
  deriving (Read, Show)

-- | The autostart state. This state is persisted across XMonad restarts.
data AutostartState = AutostartState
  { alreadyLaunched :: Bool
  -- ^ Whether the autostart programs were already launched this session.
  , pendingLaunches :: [Launch]
  -- ^ The launches that can still move windows, oldest first.
  }
  deriving (Read, Show)

-- Boilerplate to allow XMonad to persist the state.
instance ExtensionClass AutostartState where
  initialValue = AutostartState False []
  extensionType = PersistentExtension

-- | A command from the config file.
data ConfiguredCommand = ConfiguredCommand
  { windowClass :: Maybe String
  -- ^ The window class given with @class="..."@.
  , spawnTimeout :: Maybe Double
  -- ^ The seconds given with @spawnTimeout=...@.
  , commandLine :: String
  -- ^ The command line to run.
  }

-- | An option in a command's @{...}@ block.
data CommandOption
  = -- | The window class given with @class="..."@.
    WindowClassOption String
  | -- | The seconds given with @spawnTimeout=...@.
    SpawnTimeoutOption Double

type Parser = Parsec Void String

-- | Parse lines of the form
-- @NUM: {class="...", spawnTimeout=1.5} command, command, ...@, where the
-- @{...}@ block and each option in it are optional.
autostartConfig :: Parser [(WorkspaceId, [ConfiguredCommand])]
autostartConfig = space *> many (workspaceLine <* space) <* eof
 where
  workspaceLine =
    (,)
      <$> (some digitChar <* hspace <* char ':')
      <*> (configuredCommand `sepBy1` char ',')
  configuredCommand = do
    options <- hspace *> option [] (commandOptions <* hspace)
    line <- dropWhileEnd isSpace <$> some (noneOf ",\n")
    pure
      ConfiguredCommand
        { windowClass = listToMaybe [c | WindowClassOption c <- options]
        , spawnTimeout = listToMaybe [s | SpawnTimeoutOption s <- options]
        , commandLine = line
        }
  commandOptions =
    between
      (char '{' <* hspace)
      (char '}')
      (commandOption `sepBy` (char ',' <* hspace))
  commandOption = (windowClassOption <|> spawnTimeoutOption) <* hspace
  windowClassOption = WindowClassOption <$> (optionKey "class" *> quotedString)
  spawnTimeoutOption =
    SpawnTimeoutOption <$> (optionKey "spawnTimeout" *> secondsValue)
  optionKey name = string name *> hspace *> char '=' *> hspace
  quotedString = char '"' *> manyTill L.charLiteral (char '"')
  secondsValue =
    try L.float <|> (fromIntegral <$> (L.decimal :: Parser Integer))

-- | The current time, in POSIX seconds.
getCurrentPosixTime :: IO Double
getCurrentPosixTime = realToFrac <$> getPOSIXTime

-- | Log a message to stderr, which ends up in the X session's journal.
logMessage :: String -> IO ()
logMessage = hPutStrLn stderr . ("autostart: " ++)

-- | Whether the process is still running.
processIsRunning :: ProcessID -> IO Bool
processIsRunning processId =
  either (const False) (const True)
    <$> (E.try (signalProcess nullSignal processId) :: IO (Either E.IOException ()))

-- | Read and parse the autostart config file, giving an error message if
-- either fails.
readAutostartConfig
  :: FilePath -> IO (Either String [(WorkspaceId, [ConfiguredCommand])])
readAutostartConfig configPath = do
  configContents <-
    E.try (readFile configPath) :: IO (Either E.IOException String)
  pure $
    first show configContents
      >>= first errorBundlePretty . parse autostartConfig configPath

-- | Launch the programs in @$XDG_CONFIG_HOME/xmonad/autostart@.
autostart :: X ()
autostart = do
  AutostartState {alreadyLaunched} <- XS.get
  unless alreadyLaunched $ do
    XS.modify (\s -> s {alreadyLaunched = True})
    configPath <- io (getXdgDirectory XdgConfig "xmonad/autostart")
    config <- io (readAutostartConfig configPath)
    case config of
      Left configError -> io (logMessage configError)
      Right configEntries -> do
        -- Collect the launched entries and spawn them.
        launchTime <- io getCurrentPosixTime
        let configuredCommands = concatMap sequenceA configEntries
        startedLaunches <- forM configuredCommands (launchCommand launchTime)
        -- Save the launches we started as pending.
        XS.modify (\s -> s {pendingLaunches = startedLaunches})
 where
  launchCommand :: Double -> (WorkspaceId, ConfiguredCommand) -> X Launch
  launchCommand launchTime (workspaceId, configuredCommand) = do
    let ConfiguredCommand {windowClass, spawnTimeout, commandLine} =
          configuredCommand
    spawnedProcessId <- spawnPID commandLine
    pure
      Launch
        { processId = spawnedProcessId
        , workspace = workspaceId
        , windowClass
        , phase =
            maybe WaitingForWindow (WatchingSpawns . (launchTime +)) spawnTimeout
        }

-- | Move windows of autostarted programs to their workspace.
-- A window is detected in one of two ways:
--
-- * The PID of the launched process creates a window
-- * The class of a window matches the one specified in the config, if present
--
-- If a timer is specified, all windows created within the timespan are moved.
-- Otherwise, only the first window is moved.
autostartManageHook :: ManageHook
autostartManageHook = do
  timeNow <- liftIO getCurrentPosixTime
  AutostartState {pendingLaunches} <- liftX XS.get
  activeLaunches <- liftIO (filterM (isActive timeNow) pendingLaunches)
  windowClassName <- className
  processAncestry <- maybe (pure []) (liftIO . getPPIDChain) =<< pid
  let ownsWindow Launch {processId, windowClass} =
        processId `elem` processAncestry || windowClass == Just windowClassName
      owningLaunch = find ownsWindow activeLaunches
      completedBy Launch {processId = owner} Launch {processId, phase} =
        case phase of
          WaitingForWindow -> owner == processId
          WatchingSpawns _ -> False
      remainingLaunches =
        filter (not . maybe (const False) completedBy owningLaunch) activeLaunches
  liftX (XS.modify (\s -> s {pendingLaunches = remainingLaunches}))
  maybe idHook (\Launch {workspace} -> doShift workspace) owningLaunch
 where
  isActive timeNow Launch {processId, phase} = case phase of
    WatchingSpawns deadline -> pure (timeNow <= deadline)
    WaitingForWindow -> processIsRunning processId
