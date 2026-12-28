{-# OPTIONS_GHC -threaded #-}
module Main where
import XMonad

import XMonad.Actions.FloatKeys
import XMonad.Actions.NoBorders
import XMonad.Hooks.DynamicLog
import XMonad.Hooks.ManageDocks
import XMonad.Hooks.ManageHelpers
import XMonad.Hooks.StatusBar as SB
import XMonad.Hooks.StatusBar.PP as SBP

import XMonad.Util.EZConfig
import XMonad.Util.NamedActions

import Autostart

import XMonad.Layout.LayoutModifier (ModifiedLayout)
import XMonad.Layout.Magnifier
import XMonad.Layout.ThreeColumns
import XMonad.Layout.MultiToggle.Instances
import XMonad.Layout.NoBorders
import XMonad.Layout.Fullscreen
import qualified XMonad.Layout.MultiToggle as MT
import qualified XMonad.StackSet as W

import XMonad.Hooks.EwmhDesktops
import Graphics.X11.ExtraTypes.XF86
import Data.List (stripPrefix, isPrefixOf)
import Data.Maybe (fromMaybe)


main :: IO ()
main = do
  xmonad
    . ewmhFullscreen
    . ewmh
    . myStatusBar
    . docks
    . addDescrKeys ((mod4Mask, xK_F1), unlines . showKmSimple) myKeybindings
    $ myConfig

-- | Type synonym for my layout. Holy hell this is a mess.
type MyLayout =
  ModifiedLayout
    AvoidStruts
    ( Choose
        (ModifiedLayout FullscreenFull (ModifiedLayout SmartBorder
            (ModifiedLayout AvoidStruts Full)))
        (Choose Tall (Choose (Mirror Tall) (ModifiedLayout Magnifier ThreeCol)))
    )

myConfig :: XConfig MyLayout
myConfig = def
    { modMask    = mod4Mask      -- Rebind Mod to the Super key
    , layoutHook = myLayout      -- Use custom layouts
    , manageHook = autostartManageHook <> myManageHook  -- Match on certain windows
    , focusFollowsMouse = False
    , clickJustFocuses   = False
    , terminal = "kitty"
    , normalBorderColor  = "#dddddd" -- light gray (default)
    , focusedBorderColor = "#1681f2" -- blue
    , startupHook = myStartupHook
    }
  `additionalKeysP`
    [ ("M-S-z", spawn "xscreensaver-command -lock")
    , ("M-C-s", unGrab *> spawn "scrot -s"        )
    ]

myStartupHook :: X ()
myStartupHook = do
  autostart

myStatusBar :: LayoutClass l Window => XConfig l -> XConfig l
myStatusBar = SB.withSB $ SB.statusBarPropTo "_XMONAD_LOG_1" "xmobar-single" (pure simplePP)
                        <> def { SB.sbLogHook = windowsLog }

windowsWidth :: Int
windowsWidth = 40

windowsLog :: X ()
windowsLog = do
  ws <- gets windowset
  let wins = W.integrate' . W.stack . W.workspace $ W.current ws
  names <- mapM (fmap (take 12) . runQuery className) wins
  let shown = fit 0 (zip wins names)
      hidden = length wins - length shown
      more = if hidden > 0 then " +" ++ show hidden else ""
      visible = length (unwords (map snd shown) ++ more)
      fmt (w, c) = (if Just w == W.peek ws then id else SBP.xmobarColor "gray50" "") (SBP.xmobarRaw c)
  SB.xmonadPropLog' "_XMONAD_WINDOWS" $
    unwords (map fmt shown) ++ more ++ replicate (windowsWidth - visible) ' '
  where
    fit :: Int -> [(Window, String)] -> [(Window, String)]
    fit _ [] = []
    fit n ((w, c) : rest)
      | n + length c > windowsWidth - 3 = []
      | otherwise = (w, c) : fit (n + length c + 1) rest

myKeybindings :: XConfig Layout -> [((KeyMask, KeySym), NamedAction)]
myKeybindings conf@XConfig {XMonad.modMask = modm} =
  keySet "Audio"
    [ key "Mute"          (0, xF86XK_AudioMute              ) $ spawn "amixer -q set Master toggle"
    , key "Lower volume"  (0, xF86XK_AudioLowerVolume       ) $ spawn "amixer -q set Master 5%-"
    , key "Raise volume"  (0, xF86XK_AudioRaiseVolume       ) $ spawn "amixer -q set Master 5%+"
    , key "Play / Pause"  (0, xF86XK_AudioPlay              ) $ spawn $ playerctl "play-pause"
    , key "Stop"          (0, xF86XK_AudioStop              ) $ spawn $ playerctl "stop"
    , key "Previous"      (0, xF86XK_AudioPrev              ) $ spawn $ playerctl "previous"
    , key "Next"          (0, xF86XK_AudioNext              ) $ spawn $ playerctl "next"
    , key "Inc Screen"    (0, xF86XK_MonBrightnessUp        ) $ spawn "/run/current-system/sw/bin/brightnessctl -q s +10%"
    , key "Dec Screen"    (0, xF86XK_MonBrightnessDown      ) $ spawn "/run/current-system/sw/bin/brightnessctl -q s 10%-"
    ] ^++^
  keySet "Launchers"
    [ -- key "Terminal"      (modm .|. shiftMask  , xK_Return  ) $ spawn (XMonad.terminal conf)
    -- , key "Lock screen"   (modm .|. controlMask, xK_l       ) $ spawn screenLocker
      -- key "Emacsclient" (modm, xK_n) $ spawn "ec"
      key "dmenu" (modm, xK_p) $ spawn "dmenu_run -i"
    , key "Network Manager (dmenu)" (modm, xK_n) $ spawn "networkmanager_dmenu -i"
    , key "Emacs Everywhere"    (modm, xK_grave) $ spawn "emacsclient --eval '(emacs-everywhere)'"
    ] ^++^
  keySet "Layouts"
    [ key "Next"          (modm              , xK_space     ) $ sendMessage NextLayout
    , key "Reset"         (modm .|. shiftMask, xK_space     ) $ setLayout (XMonad.layoutHook conf)
    , key "Fullscreen"    (modm              , xK_f         ) $ sendMessage (MT.Toggle NBFULL)
    , key "Toggle XMobar & Borders" (modm    , xK_m         ) $ do
        spawn xmobarToggleCommand
        withFocused toggleBorder
        -- sendMessage ToggleStruts
    , key "Restart XMobar" (modm .|. shiftMask, xK_m) $ do
        killAllStatusBars
        startAllStatusBars
    -- NB: to toggle XMobar, use modm + xK_b
    ] ^++^
  keySet "Windows"
    [ key "Close focused"   (modm              , xK_BackSpace) kill
    ] ^++^
  keySet "Utilities"
    [ key "Take Screenshot" (0, xK_Print) $ spawn "flameshot gui"
    ]
  where
    keySet :: String -> [((KeyMask, KeySym), NamedAction)] -> [((KeyMask, KeySym), NamedAction)]
    keySet s ks = subtitle s : ks

    key :: String -> (KeyMask, KeySym) -> X () -> ((KeyMask, KeySym), NamedAction)
    key n k a = (k, addName n a)

    playerctl :: String -> String
    playerctl c  = "playerctl --player=spotify,%any " <> c

    xmobarToggleCommand :: String
    xmobarToggleCommand = "dbus-send --session --dest=org.Xmobar.Control --type=method_call '/org/Xmobar/Control' org.Xmobar.Control.SendSignal 'string:Toggle 0'"

myManageHook :: ManageHook
myManageHook = composeAll
    [ className =? "Gimp" --> doFloat
    , emacsEverywhere     --> doCenterFloat
    , isDialog            --> doFloat
    ]
 where
   emacsEverywhere :: Query Bool
   emacsEverywhere = do
     wTitle <- title
     let prefix pre = isPrefixOf pre wTitle
     pure $ prefix "Emacs Everywhere" || prefix "emacs-everywhere"

myLayout :: MyLayout Window
myLayout = avoidStrutsOn [U] (fullscreenFull (smartBorders (avoidStrutsOn [U] Full)) ||| tiled ||| Mirror tiled ||| threeCol)
  where
    threeCol :: ModifiedLayout Magnifier ThreeCol Window
    threeCol = magnifiercz' 1.3 $ ThreeColMid nmaster delta ratio

    tiled :: Tall Window
    tiled    = Tall nmaster delta ratio

    nmaster :: Int
    nmaster  = 1      -- Default number of windows in the master pane

    ratio :: Rational
    ratio    = 1/2    -- Default proportion of screen occupied by master pane

    delta :: Rational
    delta    = 3/100  -- Percent of screen to increment by when resizing panes

simplePP :: PP
simplePP = SBP.def { SBP.ppLayout = const ""
                   , SBP.ppHidden = const ""
                   , SBP.ppCurrent = SBP.xmobarColor "gray40" ""
                   , SBP.ppTitle = ellipsis 35 . stripOrg
                   , SBP.ppSep = ":"
                   , SBP.ppUrgent = const (SBP.xmobarColor "orangered3" "" "*")
                   }
  where
    ellipsis :: Int -> String -> String
    ellipsis n s | length s > n = take (n - 3) s ++ " ..."
                 | otherwise = s

    stripOrg :: String -> String
    stripOrg s = fromMaybe s (stripPrefix "~/org/doc/" s)
