# More made-up jobs and candidates for trying HirePurpose locally, on top of the
# small set in db/seeds.rb. Load it with: bin/rails sample_data:load
#
# It's separate because the verify-hirepurpose checks were worked out by hand
# from db/seeds.rb and need that set to stay as it is.

account = Account.find_by(name: "Sample Company")
maya, sam, priya, jordan = %w[ maya sam priya jordan ].map { |name| account&.users&.find_by(email_address: "#{name}@example.com") }

designer = account&.jobs&.find_by(title: "Product Designer")

if [ maya, sam, priya, jordan, designer ].any?(&:nil?)
  puts "Skipped the extra sample data: the sample company isn't here, or it's been changed."
  return
elsif account.jobs.exists?(title: [ "Front-End Engineer", "Customer Success Lead", "Marketing Writer" ])
  puts "The extra sample data is already loaded."
  return
end

NOTES = {
  1 => [ "Not for us. Talked over everyone and hadn't read the job post.", "Couldn't explain anything on their own resume." ],
  2 => [ "Nice person, wrong job. Most of the experience is somewhere else.", "Struggled with the basics and didn't ask questions." ],
  3 => [ "Some good moments, some vague ones. I'd want another conversation.", "Could go either way. Strong start, then ran out of examples." ],
  4 => [ "Clear, curious and easy to work with. A few gaps we can teach.", "Really solid. Asked better questions than I did." ],
  5 => [ "Can they start Monday?", "Best conversation I've had all month. Let's not lose them." ]
}.freeze
ANSWERS = {
  1 => "Gave a one-line answer and moved on.",
  2 => "Stayed general, even when asked for details.",
  3 => "Decent example, but it wasn't clear what they did themselves.",
  4 => "Specific story, owned the mistakes, explained the tradeoffs.",
  5 => "Walked through it step by step and said what they'd do differently now."
}.freeze

# feeling: 1 (Hell no) to 5 (Hire this person). Ratings are set around it.
review = lambda do |candidate, user, feeling, submit: true, status: nil|
  metrics = candidate.job.metrics.includes(:questions).to_a
  ratings = metrics.each_index.map { |index| (feeling + (feeling.between?(2, 4) && index == 1 ? 1 : 0)).clamp(1, 5) }
  pick = candidate.name.length % 2
  evaluation = candidate.evaluations.new(user: user, round: candidate.round)
  evaluation.save_draft(
    status: status,
    overall_note: NOTES[feeling][(pick + user.name.length) % 2],
    scores: metrics.zip(ratings).to_h { |metric, rating| [ metric.id.to_s, { value: rating, note: "" } ] },
    answers: metrics.flat_map(&:questions).to_h { |question| [ question.id.to_s, ANSWERS[feeling] ] }
  )
  evaluation.submit || raise(evaluation.errors.full_messages.to_sentence) if submit
end

# Each entry after the name is one round's feedback, so a candidate with two
# entries is in the second round. An empty one means nobody has reviewed yet.
add = lambda do |job, name, *rounds, reject: false, files: false|
  handle = name.parameterize(separator: ".")
  candidate = job.candidates.create!(name: name, round: job.rounds.first, email: "#{handle}@example.com",
    phone: "555-01#{format("%02d", name.sum % 100)}", portfolio_url: "https://example.com/#{name.parameterize}")
  if files
    { resume: "Resume", cover_letter: "Cover letter" }.each do |kind, label|
      candidate.public_send(kind).attach(io: StringIO.new("#{name}\n#{label}\n\nThis is a sample file."), filename: "#{name.parameterize}-#{label.parameterize}.txt", content_type: "text/plain")
    end
  end

  rounds.each.with_index do |feedback, index|
    candidate.advance(from: candidate.round_id, to: candidate.round.next_round.id) if index.positive?
    feedback.each { |user, feeling| review.(candidate, user, feeling) }
  end
  candidate.reject! if reject
  candidate
end

ActiveRecord::Base.transaction do
  # More company on the board you already have.
  add.(designer, "Harper Quinn", { maya => 5, sam => 5 }, { sam => 4 }, files: true)
  add.(designer, "Indigo Flores", { maya => 4, sam => 5 }, { sam => 5, priya => 4 }, { jordan => 5 }, files: true)
  add.(designer, "Jules Okafor", { maya => 3, sam => 2 })
  add.(designer, "Kit Larsen", { sam => 1 })
  add.(designer, "Lennon Baptiste-Montgomery", { maya => 4, sam => 3 }, { priya => 3, sam => 2 }, {})
  add.(designer, "Marlowe Diaz", { maya => 2, sam => 1 }, reject: true)
  add.(designer, "Noor Haddad", { maya => 4, sam => 4 }, { priya => 2, sam => 2 }, reject: true)

  # A busy job Maya manages, with more metrics and a take-home round.
  engineer = Job.build_for(maya, {
    title: "Front-End Engineer",
    description: "Build the parts of the product people touch.\n\nYou'll pair with designers, care about speed and accessibility, and leave things tidier than you found them.",
    metrics_attributes: [
      { name: "Code quality", weight: 30, questions_attributes: [ { text: "Show us something you built and what you'd change now.", required: true } ] },
      { name: "Debugging", weight: 25, questions_attributes: [ { text: "Tell me about the strangest bug you've fixed." } ] },
      { name: "Accessibility", weight: 20 },
      { name: "Teamwork", weight: 25, questions_attributes: [ { text: "When did you last change your mind at work?" } ] }
    ]
  }, round_names: [ "Phone call", "Take-home", "Team interview", "Final" ])
  engineer.save!
  [ sam, priya, jordan ].each { |user| engineer.add_member(user, role: :panelist) }
  call, take_home, team, last = engineer.rounds.to_a
  call.update!(reviewers: [ maya ], viewer_rounds: [ team, last ])
  take_home.update!(reviewers: [ sam, jordan ], viewer_rounds: [ take_home, team ])
  team.update!(reviewers: [ maya, sam, priya, jordan ], viewer_rounds: [ team ])
  last.update!(reviewers: [ maya, priya ])

  add.(engineer, "Oakley Brandt", {})
  add.(engineer, "Parker Nguyen", { maya => 3 })
  add.(engineer, "Quincy Adeyemi", { maya => 4 }, { sam => 4 }, files: true)
  add.(engineer, "Remy Castellano", { maya => 4 }, { sam => 2, jordan => 3 })
  add.(engineer, "Sage Whitfield", { maya => 5 }, { sam => 5, jordan => 4 }, { priya => 5, sam => 4 }, files: true)
  add.(engineer, "Tatum Ivanov", { maya => 3 }, { sam => 4, jordan => 3 }, { maya => 3, priya => 4, jordan => 2 })
  add.(engineer, "Umber Kowalski", { maya => 4 }, { sam => 5, jordan => 5 }, { maya => 5, priya => 4, jordan => 5, sam => 5 }, { priya => 5 }, files: true)
  add.(engineer, "Vesper Lindqvist", { maya => 1 }, reject: true)
  add.(engineer, "Wren Abernathy", { maya => 3 }, { sam => 1, jordan => 2 }, reject: true)

  # Sam runs this one. Maya is only a panelist here, and the first round is
  # private, so she sees less than Sam does.
  success = Job.build_for(sam, {
    title: "Customer Success Lead",
    description: "Be the person customers are glad to hear from.",
    metrics_attributes: [
      { name: "Listening", weight: 40, questions_attributes: [ { text: "Tell me about a customer you couldn't make happy.", required: true } ] },
      { name: "Product sense", weight: 30 },
      { name: "Writing", weight: 30 }
    ]
  }, round_names: [ "Screen", "Role play" ])
  success.save!
  success.add_member(maya, role: :panelist)
  success.add_member(jordan, role: :panelist)
  first_round, role_play = success.rounds.to_a
  first_round.update!(reviewers: [ sam, jordan ])
  role_play.update!(reviewers: [ maya, jordan ], viewer_rounds: [ role_play ])

  add.(success, "Xen Papadakis", { jordan => 3 })
  add.(success, "Yael Thornton", { sam => 4, jordan => 4 }, {})
  add.(success, "Zuri Campbell", { sam => 4, jordan => 5 }, { jordan => 4 }, files: true)
  unfinished = add.(success, "Arden Vasquez", { sam => 3, jordan => 4 }, {})
  review.(unfinished, maya, 3, submit: false)

  # Nothing here yet: metrics can still be edited, and there's an invitation.
  writer = Job.build_for(maya, {
    title: "Marketing Writer",
    description: "Say true things in plain words.",
    metrics_attributes: [ { name: "Writing", weight: 50 }, { name: "Curiosity", weight: 30 }, { name: "Editing", weight: 20 } ]
  }, round_names: [ "Writing sample", "Interview" ])
  writer.save!
  writer.invitations.create!(email_address: "new.colleague@example.com", role: :panelist, invited_by: maya, round_ids: writer.rounds.ids)
end

puts "Added the extra sample data."
