module ApplicationHelper
  LOGO_PATH = Rails.root.join("app/assets/images/HirePurposeLogo.svg")

  # Inlined so the lettering can follow the accent color.
  def logo
    svg = LOGO_PATH.read[/<svg.*<\/svg>/m].sub("<svg", '<svg aria-hidden="true"')
    tag.span svg.html_safe, class: "logo", role: "img", aria: { label: "HirePurpose" }
  end

  # Cards take turns with four colors. A round keeps its color on every page.
  def tint(index) = "tint-#{index % 4}"
  def round_tint(round) = tint(round.position - 1)
end
