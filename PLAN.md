# HirePurpose V1 Build Order

How V1 gets built. What it does is in [SPEC.md](SPEC.md); how it looks is in [DESIGN.md](DESIGN.md).

The rebuild stays in this repo, on Rails with Hotwire and SQLite. Login, password reset, Kamal and the logo stay. The candidate model, screens and styles are replaced. Each step ships with tests and leaves the app working.

1. **Foundation**: upgrade Ruby and Rails, run CI on pushes to `master` (it currently watches `main`), remove the old candidate code.
2. **Design base**: color tokens, fonts, light and dark, shared buttons, inputs and cards. Draw the five faces and the pending face, and check them at small and large sizes.
3. **Accounts and jobs**: signing up creates an account. Jobs, members and roles, metrics with weights, questions under metrics, rounds and reviewers.
4. **Candidates**: add with contact fields and files, copy to another job, advance, reject, restore, delete.
5. **Feedback**: metric ratings and notes, question notes, overall note, suggested status, drafts, submit.
6. **Visibility and ranking**: round sharing, then the job page with faces and rankings built from only what the viewer can see. Test every sharing case here; a mistake leaks private feedback.
7. **Home**: candidates waiting on your feedback, across jobs.
8. **Invitations**: set up email sending (production still has placeholder settings), then invite links.
9. **Launch**: accessibility check, new README, sample data, deploy.

## To decide

- **Existing production data** (before step 1): keep anything from the current app, or start fresh?
- **Editing a job after feedback exists** (before step 5): changing metrics or weights would change submitted scores. Suggested: lock metrics and weights once the first feedback is submitted.
- **Email provider** (before step 8).
