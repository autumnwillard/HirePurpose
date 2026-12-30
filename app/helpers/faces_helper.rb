module FacesHelper
  FACE_NAMES = {
    hell_no: "Hell no",
    not_a_fit: "Not a fit",
    on_the_fence: "On the fence",
    strong_contender: "Strong contender",
    hire_this_person: "Hire this person",
    pending: "Pending"
  }.freeze

  # Brows and mouth for each face. Pending has no expression.
  FACE_LINES = {
    hell_no: [ "M30 39 L44 46", "M70 39 L56 46", "M36 75 Q50 60 64 75" ],
    not_a_fit: [ "M28 42 L41 37", "M72 42 L59 37", "M39 73 Q50 66 61 73" ],
    on_the_fence: [ "M30 41 H42", "M58 36 Q65 31 72 36", "M39 71 L61 68" ],
    strong_contender: [ "M36 66 Q50 80 64 66" ],
    hire_this_person: [ "M30 44 Q36 38 42 44", "M58 44 Q64 38 70 44", "M31 64 Q50 90 69 64" ]
  }.freeze

  def face(status, size: :small)
    status = status.to_sym
    name = FACE_NAMES.fetch(status)

    tag.span class: [ "face", "face--#{size}", "face--#{status}" ], role: "img", aria: { label: name }, data: { name: name } do
      render "shared/face", crown: status == :hire_this_person, lines: FACE_LINES[status]
    end
  end
end
