# HirePurpose V1 Build Order

How V1 gets built. What it does is in [SPEC.md](SPEC.md); how it looks is in [DESIGN.md](DESIGN.md).

V1 is a new app in this repo, on Rails with Hotwire and SQLite. Only the logo carries over from the old version; no other code or data does. Each step ships with tests and leaves the app working.

1. **Foundation** (done): replace the old app with a newly generated one on Ruby 4.0 and Rails 8.1, bring over the logo, and set up login, password reset, and CI on pushes to `master`.
2. **Design base** (done): color tokens, fonts, light and dark, shared buttons, inputs and cards. Draw the five faces and the pending face, and check them at small and large sizes.
3. **Accounts and jobs** (done): signing up creates an account. Jobs, members and roles, metrics with weights, questions under metrics, rounds and reviewers.
4. **Candidates** (done): add with contact fields and files, copy to another job, advance, reject, restore, delete.
5. **Feedback** (done): metric ratings and notes, question notes, overall note, suggested status, drafts, submit.
6. **Visibility and ranking** (done): round sharing, then the job page with faces and rankings built from only what the viewer can see. Test every sharing case here; a mistake leaks private feedback.
7. **Home** (done): candidates waiting on your feedback, across jobs.
8. **Invitations** (done): set up email sending, then invite links.
9. **Launch** (done): accessibility check, new README, sample data, production settings. Not deployed.

## How agents build it

1. Turn each spec rule into a test before building it, especially who can see which feedback.
2. Don't change or remove those tests to make work pass without the owner's approval.
3. Build in small steps. Anything involving permissions gets a separate review.
4. Check production setup explicitly: background jobs, email, file storage and backups.

## Before deploying

See the checklist in [README.md](README.md#before-the-first-deploy). An email provider still has to be chosen.
