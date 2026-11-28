#              .       '
#              : .ldOxXO0k,..
#           cl;OKXKKKKXKXXKXXl.';
#          .lKXKKXXXKKKXXXXXXXXk.
#          .0KXKxl:'....cKXXKXXXo.
#          ,XKko'........;KXXXXXl'
#            cdllc..';:l'..xc'Oc.
#             ;ccc.........:o0Xo
#               ;'.........,:K0
#                ,,.......,,ck,
#                 ;'...'co..:.
#                  ::,dxl;..,,
#                    'oo:...'. .
#                   ::;o..''.   .
#                ':c;:oo'.,.    .. ..
#            .;:cccclol:',.     .        .
#        ':::cccl;:;;,'':.      .           .
#        ccc;::;'......;,       ..          .
#        ;:;:;'...  ..';     ...,'...        .
#         ::c;,..   ..,'.....  ..;:,','..    .
#         .;:;'..   ...'.....  ..',:;',,,.    .
#        .,,''...     ....   ..  .';:,',,,.
#         ,''....      ...    .   .';;'','.   ..
#         .,'....      ...    .  .  .;:,'..   . .
#          c''....     ....  ..  x.  .;;,...   . .
#          c:'.. .     .'..  . ..l....'','..   . .
#          ::;..       .'... . ..........,'.   .. .
#          ,c:..    .  ..'.. . . .........:'.  ..  .
#          .c:,.     .  .'.... .     ...... .   .   .
#           c:;'        .'.... .     ..  .   .....   .
#           l:;'         ........   ...  .    .'''..  .
#           o;,'.        .'.'...      .  '     .,''''...
#          ,;;''.        .'.,...      .         ....'',...
#         ;;.....         ..'.....    .         ..........
#        ,'. .'..         .,'...        .      ..   .....'
#       ,'.  '....        .''...        .     .     ....,
#      ,... ;..  ..        .'....       .   ..      ....
#     ;... ;;               ,....       .  .       .....
#    ;'...;:..              .'..        ...        ..'.
#   ;....;:,........        '.'.        .  ..    .'',
#  '...':;c'.....        'c;''''.            .  .',,
# ....'c:::''..      .,;cxXXKo''..    .       .''',
# ;,,;c::ll,,'..',;:looodooxO0'''.    .      ..,,.
# ccc:cc:dxdoolllc:::c:::::oOX:....        ..,';
# lll:cccdl:;,;;,;;;;:;;:;::0Xx......    ...',,
# 'colllod:;;,,,,,;;;;;;:;::0XK.....   ...',,.,
#
# Main Desktop PC - RTX 3080, Ryzen 9 5900X
# https://pcpartpicker.com/user/nbd9/saved/#view=ZJBrmG

{ den, ... }:
{
  den.aspects.okabe-rintarou.includes = [
    den.aspects.os.nixos
    den.aspects.hardware
    den.aspects.hardware.nvidia
    den.aspects.hardware.xppen-drawing-tablet
    den.aspects.desktop
    den.aspects.desktop.calculator
    den.aspects.desktop.calendar
    den.aspects.desktop.de
    den.aspects.desktop.files
    den.aspects.desktop.input-method
    den.aspects.desktop.social
    den.aspects.desktop.wallpapers
    den.aspects.development
    den.aspects.development.agent
    den.aspects.development.api
    den.aspects.development.cloud
    den.aspects.development.containers
    den.aspects.development.databases
    den.aspects.development.runtimes
    den.aspects.development.editors.vscode
    den.aspects.development.editors.neovim.plugins.lang._
    den.aspects.terminal
    den.aspects.terminal.rice
    den.aspects.browsing
    den.aspects.security
    den.aspects.networking
    den.aspects.gaming
    den.aspects.gaming.vr
    den.aspects.media.drawing
    den.aspects.media.documents
    den.aspects.media.music
    den.aspects.media.reading
    den.aspects.media.sports
    den.aspects.media.office
    den.aspects.media.youtube
    den.aspects.okabe-rintarou.hardware
    den.aspects.okabe-rintarou.hardware-configuration
    den.aspects.okabe-rintarou.encryption
    den.aspects.okabe-rintarou.rgb
    den.aspects.okabe-rintarou.displays
    den.aspects.okabe-rintarou.gpu-monitoring
  ];
}
