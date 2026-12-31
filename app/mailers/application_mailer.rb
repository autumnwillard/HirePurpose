class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "HirePurpose <hello@hirepurpose.app>")
  layout "mailer"
end
