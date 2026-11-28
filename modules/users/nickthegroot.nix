{ den, ... }:
{
  den.aspects.nickthegroot.includes = [
    den.batteries.primary-user
    den.aspects.nickthegroot.identity
    den.aspects.notes
    den.aspects.media
    den.aspects.security.credentials
    den.aspects.education.language
  ];

  den.aspects.nickthegroot.user.description = "Nick DeGroot";

  den.aspects.nickthegroot.identity = { user, ... }: {
    homeManager.programs.git = {
      settings.user = {
        name = user.fullName;
        email = user.mail;
      };
      includes = [
        {
          condition = "gitdir:~/Work/";
          contents.user.email = user.workMail;
        }
      ];
    };
  };
}
