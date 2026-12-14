#                             ......  ...
#                  ........................
#                 ..........................
#                ............................
#               .......................'....
#               ............................
#               ..... ......:;.:;...,..;....
#             ......  ll ..,xxlcoKKKdl0k.....
#            ...... ...x; ..xo0XWWWxllo:.....
#           ............co..oWWWWWWWWWX. . ..
#          .  ............ckkNWWWWWWWX'  . ..
#            ........... ...lKWWWWWNo. . .  .
#           ............. xd;kKNWO:.  .....
#          ...........  ..:k000;.    .  .. .
#         ...........  .,kdk00Kc.....    .  .
#        ............cxc,;xKKXXKKKOol;..:.
#       .......  ,c;'''dOc,cKXXXXKKOlo,'ok.
#     .......   ;ooodl;,;OO;cKNXNWNXdc:;;0K;
#   ......     .loookOko;,lOdkXXXXXXkcc,,xK0'
#    ....      ,cood0000k:';xdcOKKKKo:d:,:0Kk
#   ....      .'loodKKKKKOc.'oc;cxOl,cX0''x0KO.
#   ...        .clodKKKKKO0o''x0dc'''KNN;'cxKKK'
#   ...  ..  .  ,lod0KK0000Ko',OXNK0dNNN,'co0KKO
#   ..   ..     .cooOO0K00000xO0KKN0x00x..ddx00Kd
#  .. .  ..     .:lodOk0XkkxkKXNWWWWWo'lOkkxd00OOk.
#  .. ......    .::lokkk0XK0Oxx0XKNNWX;'lOKKK000OkO;
# ..  .. ...    .::cookxk0K0kkkOOxdd:'''ckOKKK0OKOxKx.
# ..   . ....   .lcccodkxkOKKKKKKKKK0xlcokxxkOOxkxxd0k
# ...  .  .     .lolcloxkxkOKKKKKKKKKKK0OOO0000KKKKO:.
# ....  .       .lllllcoxkkkk0KKKKKKKKKKKKK0KKKK0KK0x'
#  .... .       .olllolldxxxxkkO00KKKKKK000OOkkOOOkdo.
#  ......       .olllooolodxxxxkkkkkkxxddddxdddoolc::
#  . ....       .olllooxxxdoooodddxdddoooolll,....
#    .....      'ooooodkkkkkkkxdolll;''lllodx.
#    .. ..      ,ooooodkkxkkkkxddddd:..dddddx'
#    .. ....    ,lloodxOOkkkkkkddddd:..ddxxkkc
#    .. ..      ;lloodxOKOOOO000Okxdl..xkOO0Kk
#     .  .      clllodk0K0OOOO0KKKKKk''OKKKKKK
#              .ooooodk0KK0OOOO0KKKK0,,OKKKKKK.
#              :lllooxO0KK0OOO000KKK0,,OKKKKKK.
#             .llooooxOKKKK00O000KKK0,,OKKKKKK:
#             :llooodO0KKKKK000000KK0,,OKKKKKKd
#            .lollooxO0KKKKK00000KKKK,,OK0KKKK0
#            ;ooolloxO0KKKKKK00000KK0''O00KKKKK
#            oooooooxOKKKKKKK000000K0''O000KKKK.
#           .cooooodxOKKKKKKK000000KO''k000KKKK:
#           ..,;;;;:clooooooooooooool..lllloooo:
#
# Work Laptop, 2021 M1 MacBook Pro

{ den, ... }:
{
  den.aspects.hiyajou-maho.includes = [
    den.aspects.os.darwin
    den.aspects.work.digs
    den.aspects.education.language
    den.aspects.desktop
    den.aspects.desktop.calendar
    den.aspects.desktop.wallpapers
    den.aspects.development
    den.aspects.development.agent
    den.aspects.development.agent.claude-code
    den.aspects.development.api
    den.aspects.development.cloud
    den.aspects.development.containers
    den.aspects.development.databases
    den.aspects.development.runtimes
    den.aspects.development.editors.vscode
    den.aspects.development.editors.neovim.plugins.lang._
    den.aspects.terminal
    den.aspects.browsing
    den.aspects.networking
    den.aspects.media.music
    den.aspects.gaming.games
  ];
}
