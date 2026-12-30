# Safe to run more than once.

if Rails.env.development?
  User.find_or_create_by!(email_address: "dev@example.com") { |user| user.password = "password" }
end
