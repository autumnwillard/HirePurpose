# Sample data for trying HirePurpose locally. Everyone's password is "password".
# Start over any time with: bin/setup --reset (db/sample_data.rb adds more)

return unless Rails.env.local?
return if Account.exists?

account = Account.create!(name: "Sample Company")
people = %w[ Maya Sam Priya Jordan ].to_h do |name|
  [ name, account.users.create!(name: name, email_address: "#{name.downcase}@example.com", password: "password") ]
end
maya, sam, priya, jordan = people.values

job = Job.build_for(maya, {
  title: "Product Designer",
  description: "Design features from first sketch to launch, working closely with engineers.",
  metrics_attributes: [
    { name: "Craft", weight: 40, questions_attributes: [ { text: "Walk me through a project you're proud of.", required: true } ] },
    { name: "Problem solving", weight: 35, questions_attributes: [ { text: "Tell me about a design that didn't work out." } ] },
    { name: "Communication", weight: 25 }
  ]
}, round_names: %w[ Screen Panel Final ])
job.save!
[ sam, priya, jordan ].each { |user| job.add_member(user, role: :panelist) }

screen, panel, final = job.rounds.to_a
screen.update!(reviewers: [ maya, sam ], viewer_rounds: [ final ])
panel.update!(reviewers: [ sam, priya ], viewer_rounds: [ panel, final ])
final.update!(reviewers: [ maya, jordan ])

review = lambda do |candidate, user, ratings, note, status: nil, submit: true|
  evaluation = candidate.evaluations.new(user: user, round: candidate.round)
  evaluation.save_draft(
    status: status,
    overall_note: note,
    scores: job.metrics.zip(ratings).to_h { |metric, rating| [ metric.id.to_s, { value: rating, note: "" } ] },
    answers: job.metrics.flat_map(&:questions).select(&:required).to_h { |question| [ question.id.to_s, "Explained the choices clearly and owned the mistakes." ] }
  )
  evaluation.submit || raise(evaluation.errors.full_messages.to_sentence) if submit
end

advance = ->(candidate) { candidate.advance(from: candidate.round_id, to: candidate.round.next_round.id) }
add = ->(name, **details) { job.candidates.create!(name: name, round: screen, **details) }

alex = add.("Alex Rivera", email: "alex.rivera@example.com", phone: "555-0101", portfolio_url: "https://example.com/alex")
alex.resume.attach(io: StringIO.new("Alex Rivera\nProduct Designer\n\nThis is a sample resume."), filename: "alex-rivera.txt", content_type: "text/plain")
review.(alex, maya, [ 5, 5, 4 ], "Great portfolio and thoughtful answers.")
review.(alex, sam, [ 4, 4, 4 ], "Solid all around.")
advance.(alex)
review.(alex, sam, [ 5, 4, 5 ], "Even better in person.")
review.(alex, priya, [ 5, 5, 5 ], "I'd hire Alex today.")
advance.(alex)

blair = add.("Blair Chen", email: "blair.chen@example.com")
review.(blair, maya, [ 4, 3, 4 ], "Strong craft. A little vague on tradeoffs.")
review.(blair, sam, [ 3, 3, 4 ], "Could go either way.")
advance.(blair)
review.(blair, priya, [ 4, 4, 3 ], "Good instincts.")

casey = add.("Casey Morgan", email: "casey.morgan@example.com")
review.(casey, maya, [ 3, 3, 3 ], "Good on paper, but something felt off.", status: :not_a_fit)
advance.(casey)

drew = add.("Drew Patel", email: "drew.patel@example.com")
review.(drew, maya, [ 4, 4, 5 ], "Easy to talk to and well prepared.")
review.(drew, sam, [ 4, nil, nil ], "Need to finish this.", submit: false)

add.("Emery Walsh", email: "emery.walsh@example.com")

frankie = add.("Frankie Stone")
review.(frankie, maya, [ 1, 2, 1 ], "Hadn't looked at the job at all.")
frankie.reject!

other_job = Job.build_for(priya, { title: "Support Lead", metrics_attributes: [ { name: "Empathy", weight: 50 }, { name: "Organization", weight: 50 } ] })
other_job.save!
other_job.add_member(maya, role: :panelist, round_ids: other_job.rounds.ids)
other_job.candidates.create!(name: "Gray Thompson", round: other_job.rounds.first)
