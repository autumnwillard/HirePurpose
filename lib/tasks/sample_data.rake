namespace :sample_data do
  desc "Add a fuller set of made-up jobs and candidates to the sample company"
  task load: :environment do
    abort "Sample data is only for development and test." unless Rails.env.local?

    load Rails.root.join("db/sample_data.rb")
  end
end
