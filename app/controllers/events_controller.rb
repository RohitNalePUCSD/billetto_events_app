class EventsController < ApplicationController
  PER_PAGE = 12

  def index
    # Get view mode (cards or table)
    @view_mode = params[:view] || "cards"

    # Pagination
    @page = (params[:page] || 1).to_i
    @per_page = (params[:per_page] || PER_PAGE).to_i

    # Base query
    events = Event.includes(:votes)

    # Sorting
    @sort = params[:sort] || "date_asc"
    events = apply_sorting(events, @sort)

    # Filtering
    @filter = params[:filter] || "all"
    events = apply_filter(events, @filter)

    # Search
    if params[:search].present?
      @search = params[:search]
      events = events.where("title ILIKE ? OR description ILIKE ?", "%#{@search}%", "%#{@search}%")
    end

    # Pagination
    @total_count = events.count
    @total_pages = (@total_count.to_f / @per_page).ceil
    @page = [@page, @total_pages].min if @total_pages > 0
    @page = 1 if @page < 1

    offset = (@page - 1) * @per_page
    @events = events.offset(offset).limit(@per_page)

    # Pagination info
    @showing_from = offset + 1
    @showing_to = [@showing_from + @per_page - 1, @total_count].min
  end

  def sync
    result = Billetto::SyncEvents.new.call

    if result[:synced] > 0
      source_message = result[:source] == "billetto_api" ? "from Billetto API" : "(sample data)"
      redirect_to events_path, notice: "✅ Synced #{result[:synced]} new events #{source_message}!"
    else
      redirect_to events_path, notice: "ℹ️ No new events to sync. All events are up to date."
    end
  rescue => e
    Rails.logger.error("Sync error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    redirect_to events_path, alert: "❌ Sync failed: #{e.message}"
  end

  private

  def apply_sorting(events, sort)
    case sort
    when "date_asc"
      events.order(start_date: :asc)
    when "date_desc"
      events.order(start_date: :desc)
    when "votes_desc"
      # Sort by total votes (upvotes - downvotes) descending
      events.left_joins(:votes)
        .select("events.*,
                 COALESCE(SUM(CASE WHEN votes.vote_type = 'upvote' THEN 1 ELSE -1 END), 0) as vote_score")
        .group("events.id")
        .order("vote_score DESC")
    when "votes_asc"
      events.left_joins(:votes)
        .select("events.*,
                 COALESCE(SUM(CASE WHEN votes.vote_type = 'upvote' THEN 1 ELSE -1 END), 0) as vote_score")
        .group("events.id")
        .order("vote_score ASC")
    when "title_asc"
      events.order(title: :asc)
    when "title_desc"
      events.order(title: :desc)
    else
      events.order(start_date: :asc)
    end
  end

  def apply_filter(events, filter)
    case filter
    when "upcoming"
      events.where("start_date >= ?", DateTime.now)
    when "past"
      events.where("start_date < ?", DateTime.now)
    when "popular"
      # Events with more than 5 net votes
      events.left_joins(:votes)
        .select("events.*,
                 COALESCE(SUM(CASE WHEN votes.vote_type = 'upvote' THEN 1 ELSE -1 END), 0) as vote_score")
        .group("events.id")
        .having("COALESCE(SUM(CASE WHEN votes.vote_type = 'upvote' THEN 1 ELSE -1 END), 0) > 5")
    when "trending"
      # Events happening within next 30 days
      events.where("start_date BETWEEN ? AND ?", DateTime.now, 30.days.from_now)
    else
      events
    end
  end

  def create_sample_events
    # Create 3 sample events if none exist
    return if Event.count >= 3

    3.times do |i|
      Event.find_or_create_by(external_id: "sample_demo_#{i}") do |event|
        event.title = "Demo Event #{i + 1}"
        event.description = "This is a demo event created for testing the voting system. In production, this would sync from the Billetto API."
        event.start_date = (i + 1).weeks.from_now
        event.image_url = "https://picsum.photos/seed/demo#{i}/400/300"
      end
    end
  end
end
