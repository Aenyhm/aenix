# The monitor

The ASUS ProArt PA27UCGE, shared by the home PC and the work laptop, keeps settings in its own menu that no config reaches: set them once, from its buttons. The config sets KDE's side at each login, on each host whose `aenix.monitor` is set.

Two rules drive the choices: nothing changes the picture by itself, and the backlight stays as low as comfort allows, since it makes most of the monitor's heat.

## In the monitor's menu

| Menu | Setting | Why |
|---|---|---|
| Preset | Native | its brightness can be set, and KDE corrects its colours. sRGB is fixed at 80 nits, too dark in a lit room |
| Palette > Brightness | the lowest level that stays comfortable, against 200 by default | less light, less heat |
| Input | Auto Detection | the monitor switches by itself between the home PC on DisplayPort and the work laptop on USB-C |
| Settings > DisplayPort Stream | DP1.4 | DP1.4+USB3.2 gives half of the USB-C cable's lanes to fast USB, and halves the laptop's picture bandwidth. With DP1.4, the monitor's USB ports run at USB 2.0, enough for a keyboard, a mouse or a webcam |
| Settings > FreeSync Premium Pro | on | the adaptive sync KDE uses |
| Settings > HDR Preview | off | it shows SDR content through an HDR curve, with a brighter backlight and colours the content does not have |
| Settings > Dynamic Dimming | off | it dims and brightens the backlight as the content changes |
| Settings > Light Sync | off | it changes the brightness and colour temperature with the room's light |
| Settings > Proximity Sensor | off | it dims the monitor when it believes nobody sits in front, and can be wrong |
| Calibration | never run | the sensor calibrates every preset but Native, the one in use |

Above 60 W, the USB-C cable that charges the laptop must be rated 5 A.
