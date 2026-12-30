module ApplicationHelper
  LOGO_PATH = Rails.root.join("app/assets/images/HirePurposeLogo.svg")

  # Inlined so the lettering can follow the light or dark accent color.
  def logo
    svg = LOGO_PATH.read[/<svg.*<\/svg>/m].sub("<svg", '<svg aria-hidden="true"')
    tag.span svg.html_safe, class: "logo", role: "img", aria: { label: "HirePurpose" }
  end
end
