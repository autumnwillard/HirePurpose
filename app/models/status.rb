# How a reviewer feels about a candidate. Values share the 1-5 metric scale.
class Status < Data.define(:key, :name, :value, :from)
  ALL = [
    new(key: :hell_no, name: "Hell no", value: 1, from: 0),
    new(key: :not_a_fit, name: "Not a fit", value: 2, from: 2),
    new(key: :on_the_fence, name: "On the fence", value: 3, from: 3),
    new(key: :strong_contender, name: "Strong contender", value: 4, from: "3.7".to_r),
    new(key: :hire_this_person, name: "Hire this person", value: 5, from: "4.8".to_r)
  ].freeze

  def self.[](key) = ALL.find { |status| status.key == key.to_sym }

  # The average is rounded to one decimal first, so nothing falls between ranges.
  def self.suggested_for(average)
    rounded = average.to_r.round(1)
    ALL.reverse.find { |status| rounded >= status.from }
  end
end
