# MeTube - Development TODO

## Project Overview
Self-hosted YouTube subscription tracker with privacy focus (no Google tracking).

## Tech Stack
- Rails 8 (Hotwire/Turbo)
- SQLite3
- Active Job
- RSS feeds (no YouTube API)
- Tailwind CSS

## Implementation Plan

### Phase 1: Core Models & Database
- [ ] Create Channel model (name, channel_id, rss_url, etc.)
- [ ] Create Video model (title, video_id, published_at, thumbnail_url, etc.)
- [ ] Set up associations (Channel has_many Videos)
- [ ] Add validations and indexes

### Phase 2: Channel Management
- [ ] Create channels controller and views
- [ ] Add channel form (accepts channel_id)
- [ ] Generate RSS URL from channel_id
- [ ] List all channels
- [ ] Delete channels (cascade delete videos)

### Phase 3: RSS Fetching
- [ ] Create FetchVideosJob background job
- [ ] Parse RSS feed for channel
- [ ] Create/update Video records (idempotent)
- [ ] Extract thumbnail URLs from video_id
- [ ] Schedule job to run hourly (cron/solid_queue)

### Phase 4: Video Display & UI
- [ ] Videos index page (list all videos)
- [ ] Sort by published date (newest first)
- [ ] Filter by channel
- [ ] Filter by watch status
- [ ] Display thumbnails and metadata
- [ ] Link to YouTube video page

### Phase 5: Watch Status Tracking
- [ ] Add watch_status to Video model (unwatched/watched/archived)
- [ ] Mark as watched button (Turbo frame for instant update)
- [ ] Mark as archived button
- [ ] Mark all as watched for a channel
- [ ] Counter badges for unwatched videos

### Phase 6: Polish & UX
- [ ] Tailwind styling for all pages
- [ ] Responsive design
- [ ] Loading states
- [ ] Empty states (no channels, no videos)
- [ ] Flash messages for actions

### Future Enhancements (Low Priority)
- [ ] Embedded YouTube player
- [ ] Search/filter videos
- [ ] Export/import channel list (OPML)
- [ ] Notifications for new videos
- [ ] Favorite channels

## Notes
- RSS feeds only show last ~15 videos - hourly fetching should prevent missing content
- No tests initially - can add later if needed
- Use feature branches and merge to main
