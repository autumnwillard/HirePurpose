# Resumes and cover letters are served here, not from Active Storage's public
# links, so only people who can see the candidate can open them.
class CandidateFilesController < ApplicationController
  include ActiveStorage::Streaming
  include JobScoped
  before_action :set_candidate

  def show
    file = params[:kind] == "resume" ? @candidate.resume : @candidate.cover_letter
    raise ActiveRecord::RecordNotFound unless file.attached?

    response.headers["Cache-Control"] = "private, no-store"
    send_blob_stream file.blob, disposition: file.content_type == "application/pdf" ? :inline : :attachment
  end
end
