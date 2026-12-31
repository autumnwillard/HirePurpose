# HirePurpose

Make it easy to give and review candidate feedback in a fun, simple, visually clear way.

- [SPEC.md](SPEC.md): what it does
- [DESIGN.md](DESIGN.md): how it looks
- [PLAN.md](PLAN.md): build order and working rules
- [ROADMAP.md](ROADMAP.md): what comes after V1

## Running it

Needs the Ruby version in `.ruby-version`.

```sh
bin/setup   # install, prepare the database, start the server
bin/ci      # style, security checks and tests
```

Open http://localhost:3000. The sample data has five jobs and four people, all with the password `password`:

| Sign in as | To see |
|------------|--------|
| `maya@example.com` | A hiring manager on three jobs (one still empty), and a panelist on two |
| `sam@example.com` | A panelist with a draft to finish, and the hiring manager for Customer Success Lead |
| `priya@example.com` | A panelist on two jobs, and the hiring manager for Support Lead |
| `jordan@example.com` | A panelist on three jobs, who sees only some of the candidates and feedback |

Use a private window to be signed in as two people at once. Emails (invitations and password resets) open in your browser instead of being sent.

`bin/setup --reset` erases your local data and puts the sample data back.

The data comes in two parts: `db/seeds.rb` is the small set the `verify-hirepurpose` checks depend on, and `db/sample_data.rb` adds the rest. http://localhost:3000/design shows every shared style.

## Before the first deploy

Nothing here has been deployed. `config/deploy.yml` has a placeholder server on purpose.

1. Pick an email provider and add its SMTP details with `bin/rails credentials:edit`.
2. Set the server and image registry in `config/deploy.yml`.
3. Set up backups of the `hire_purpose_storage` volume. It holds the database and every resume.
4. Send yourself a password reset and an invitation to check email and background jobs.
