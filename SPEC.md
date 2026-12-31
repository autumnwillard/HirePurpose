# HirePurpose Spec

Make it easy to give and review candidate feedback in a fun, simple, visually clear way.

This is V1. Anything not here is in [ROADMAP.md](ROADMAP.md).

## Roles

Roles are per job. One person can be a hiring manager on one job and a panelist on another. Anyone in the account can create a job and becomes its hiring manager.

- **Hiring manager**: sets up rounds, adds, advances, rejects, restores and deletes candidates, invites panelists and other hiring managers, sees all feedback. A job always has at least one; hand off a job by adding a new hiring manager and removing yourself.
- **Panelist**: gives feedback on candidates in rounds they're assigned to. Sees other feedback only as round sharing allows.

Anyone assigned to a round, hiring managers included, gives feedback in it.

Everyone belongs to one company account. Nothing crosses accounts.

**Invitations**: a hiring manager invites someone to a job by email, as a panelist or hiring manager. The emailed link joins them to the company account and the job. Someone already in the account is just added to the job. The manager picks which rounds they review. Links work once, for 14 days after the invitation, and can be canceled. Inviting someone again replaces the old link.

## Rounds

A job has an ordered list of rounds (e.g. Screen → Panel → Final), each with a name and reviewers. A new job starts with one round containing everyone on the job.

- A candidate is in one round at a time. Reviewers see a candidate once they reach their round.
- The hiring manager advances or rejects. Advancing doesn't require all feedback; unsubmitted feedback from that round is left behind.
- Metrics are the same in every round.

**Sharing** is set per round and defaults to Private. Hiring managers always see all submitted feedback. Sharing takes effect for a candidate once they reach the viewer's round.

- **Private**: no one else sees this round's feedback, including others in the round.
- **Shared with…**: pick which rounds can see it, this round included. E.g. share Screen with Final but not Panel. Reviewers in the same round see each other's feedback only after submitting their own.

## Flows

1. **Create job**: title, description, metrics, optional interview questions, rounds. Each question belongs to one metric. Each metric is rated 1–5 and has a weight. Weights start even and can be adjusted as long as they total 100%.
   - Weights are whole percents. An uneven split gives the leftover to the first metrics (34 / 33 / 33).
   - Adding a metric resets weights to even. Removing one does too, unless the remaining weights already total 100% (its weight was cleared first).
   - Metrics, weights and questions lock once the first feedback on the job is submitted, so submitted feedback never changes.
2. **Add candidate**: name required; email, phone, LinkedIn, portfolio, resume, cover letter optional. Starts in the first round. Can be copied to another job; feedback stays with the original job.
3. **Give feedback**: rate each metric 1–5, each with its own optional note, plus a separate overall note. The app suggests a status from the weighted average; the reviewer can pick another. Save as a draft anytime; drafts are private. Submitted feedback can't be edited.
   - Interview questions appear under their metric, each with a space for the reviewer's thoughts on the candidate's answer. Questions aren't scored separately; the answers inform the metric's 1–5 rating, which carries the weight.
   - A required question needs a note before feedback can be submitted. Drafts can leave it blank.
4. **Review**: the job page ranks candidates (see Ranking). Click a reviewer's face to see their scores and notes.
5. **Advance**: the hiring manager moves a candidate to the next round, from the job page or the candidate page, after confirming. There's no moving back.
6. **Reject**: the hiring manager moves a candidate to Rejected, hiding them from the list. Rejected candidates are listed under the active ones on the job page, with a page of their own, and can be restored.
7. **Delete**: for candidates added by mistake. The hiring manager must type "delete" to confirm. Only allowed before any feedback is submitted; after that, reject instead.
8. **Home**: each user sees the candidates still waiting on their feedback, drafts included, across all their jobs. Each job shows how many active candidates are in each round, counting only the ones that person can see.

## Status

Each reviewer picks one status per candidate. The suggestion comes from their weighted average metric score, rounded to one decimal.

Status values run 1–5, the same scale as metric scores.

| Weighted avg | Suggested status | Value | Face color          |
|--------------|------------------|-------|---------------------|
| < 2       | Hell no          | 1     | Red                 |
| 2 – 2.9   | Not a fit        | 2     | Orange              |
| 3 – 3.6   | On the fence     | 3     | Yellow              |
| 3.7 – 4.7 | Strong contender | 4     | Light green         |
| 4.8 +     | Hire this person | 5     | Green, with a crown |

**Faces** are a core feature: custom illustrated, one per status, with expressions that read on their own without color. Status name shows on hover. Pending feedback shows a blank gray face. How they look is in [DESIGN.md](DESIGN.md).

## Ranking

The job page groups candidates by round. Hiring managers also see empty rounds; panelists don't, since a round may only be empty to them. Within each round, candidates are sorted by the average status value across submitted feedback, ties broken by weighted average metric score. Candidates with no feedback sit at the bottom. Drafts don't count.

Ranking uses only the feedback the viewer can see, so the order never hints at private scores. Two people may see the same candidates in a different order.

Each candidate shows one face per reviewer per round, earlier rounds included (as sharing allows); pending reviewers in the current round show a blank face. Panelists see other people's pending faces only when they can see that round's feedback.

## Data model

- `accounts`
- `users` (account)
- `jobs` (account, title, description)
- `job_members` (job, user, role: manager | panelist)
- `invitations` (job, email, role, rounds, invited by, accepted_at)
- `rounds` (job, name, position)
- `round_reviewers` (round, user)
- `round_shares` (round, viewer round)
- `metrics` (job, name, weight %)
- `questions` (metric, text, required)
- `candidates` (job, round, contact fields, files, rejected_at)
- `evaluations` (candidate, round, user, status, overall note, submitted_at; blank = draft)
- `scores` (evaluation, metric, 1–5, note)
- `question_notes` (evaluation, question, note)
