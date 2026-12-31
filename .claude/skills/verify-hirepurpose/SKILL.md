---
name: verify-hirepurpose
description: Prove HirePurpose works by driving the real app in a browser as each sample person, checking who can see which feedback, and saving screenshots. Use after changing feedback, rounds, sharing, candidates, roles, sign-in or anything on a page, before calling that work done, and when asked to verify, test by hand or show that the app works.
---

# Verify HirePurpose

`bin/ci` checks the code. This checks the running app the way people use it. Do both.

It runs its own server, on a free port, with its own database and fresh sample data. Your local data and any server on port 3000 are left alone. Emails are written to `tmp/letter_opener`, never sent.

## Check feedback privacy

```sh
.claude/skills/verify-hirepurpose/scripts/verify
```

Takes about 15 seconds and exits non-zero if anything fails. It signs in as Maya, Sam, Priya and Jordan, plus someone from another company, and checks:

- which candidates each person sees, active and rejected
- which feedback each person sees on each candidate
- that typing in the address of hidden feedback, drafts, candidates or a resume gets a 404
- that a draft doesn't reveal anyone else's feedback, submitting does, and submitted feedback can't be edited

Results, screenshots and the server log stay in `tmp/verify/evidence-<time>/`. Look at the screenshots for any page you changed; a passing check doesn't mean it looks right.

## Check anything else

```sh
.claude/skills/verify-hirepurpose/scripts/verify start    # prints the address
.claude/skills/verify-hirepurpose/scripts/verify status
.claude/skills/verify-hirepurpose/scripts/verify stop     # always, when you're done
```

Drive it with the browser tools you have, or a short Capybara script like the ones in `test/system`. Everyone's password is `password`; the people are listed in `README.md`.

| Feature | Start at | It works when |
|---|---|---|
| Create a job | Home → New job, as Maya | Weights total 100% and "Job created" appears |
| Rounds and sharing | Job → Rounds, as Maya | The people in the chosen rounds see the feedback, and no one else does |
| Add a candidate | Job → Add candidate, as Maya | They're listed in the first round and the resume opens |
| Give feedback | Home → Give feedback, as Sam | The suggested status changes with the ratings, a picked face sticks in the slot, and "Feedback submitted." appears |
| Move, reject, restore | Job page and candidate page, as Maya | Moving asks first and Cancel changes nothing. The candidate changes round, or moves to Rejected and back, and you stay on the page you were on |
| Delete | Emery Walsh, as Maya | Needs "delete" typed. Not offered once there's feedback |
| Invite someone | Job → People, as Maya | The link in `tmp/letter_opener` joins them, once |
| Looks | `/design`, and the page you changed | Lines up at desktop, tablet and phone width |

Do the real steps in the browser. Don't set things up through the console and call that proof. For anything about who can see what, check as someone who should see it **and** someone who shouldn't.

## When it fails

- **A visibility check fails:** treat it as a privacy leak until you know otherwise. Compare it with Sharing in `SPEC.md` and fix the app. Never change the expected tables to get a pass; that needs the owner's approval.
- **"Sample data matches the expected tables" fails:** `db/seeds.rb` changed. Work the tables out again by hand from `SPEC.md`, not by copying what the app shows, and tell the owner.
- **It won't start or was interrupted:** run `verify stop`, then try again. Never kill servers by name; one may be the owner's.

## Reporting

Say what you checked, as whom, what happened, and what you didn't check. Include the screenshot that shows it.

When you add a feature, add it to the table. If it changes who can see something, add it to the script too, and confirm the new check fails when you break the rule on purpose.
