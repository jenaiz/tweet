# Development Checklist

## Sprint 4.0 - Full-Text Search ✅ COMPLETED
- [x] Backend: Implement PostgreSQL full-text search with GIN indexes
- [x] Backend: Create SearchService with 6 endpoints (search, searchPosts, searchUsers, searchHashtags, trending)
- [x] Frontend: Create SearchPage with tabs (Posts, Users, Hashtags)
- [x] Frontend: Implement 500ms debounce for search input
- [x] Frontend: Show trending content when query is empty
- [x] Bug fix: UserModel email optional for search results
- [x] Bug fix: PostModel field access (userId instead of author.id)
- **Commits**: 744f99c, 20f94af, 50ca7bc, cfe13df, 66efe2d, d75e36a, 7482788

## Sprint 2.6 - Navigation & Polish ✅ COMPLETED
- [x] Bottom navigation bar with 5 items
  - [x] Home (timeline)
  - [x] Search
  - [x] Messages (placeholder)
  - [x] Notifications
  - [x] Profile
- [x] Create MainScaffold widget with IndexedStack (preserves state)
- [x] Update router to use MainScaffold for main sections
- [x] Refactor HomePage, SearchPage, NotificationsPage for compatibility
- [x] Create MessagesPage placeholder
- [x] Light/Dark theme system
  - [x] Create AppTheme with lightTheme and darkTheme
  - [x] Implement ThemeProvider with Riverpod
  - [x] Add SharedPreferences for persistence
  - [x] Theme toggle button in profile page
  - [x] Material3 design with Twitter color schemes
  - [x] System theme detection (auto light/dark based on device)
  - [x] Theme cycling: system → light → dark → system
- **Commits**: 6f1a7e1 (bottom nav), a755780 (themes), 68b8f73 (system detection)

## Sprint 2.6.1 - Dark Mode Polish ✅ COMPLETED
- [x] HomePage colors
  - [x] Remove hardcoded AppBar and TabBar colors
  - [x] Use theme colors for all text and indicators
- [x] PostCard colors
  - [x] Theme colors for borders, avatars, text
  - [x] Action buttons (reply, repost, like) use theme icons
  - [x] Avatar initials visible in light mode (grey[800]) and dark (white)
- [x] PostDetailPage colors
  - [x] Remove hardcoded white AppBar
  - [x] Theme colors for avatar, author name, content
  - [x] Proper text visibility in both modes
- [x] ReplyDialog improvements
  - [x] Distinct background for post preview (grey[100]/grey[900])
  - [x] Border to separate preview section
  - [x] Avatar background distinct from container
  - [x] All text using theme colors
- [x] UserProfilePage consistency
  - [x] Avatar initials visible in light mode
  - [x] Follow button using theme colors (not hardcoded black/white)
  - [x] Stats (followers/following) homogeneous font style
  - [x] Username, location, website with theme colors
  - [x] Divider using theme color
- **Commits**: c14d3d4 (home & cards), 88d1c63 (detail & profile), 036ce53 (avatars & consistency)

## Current Status
- **Backend**: Running on localhost:8000 ✅
- **Frontend**: Running on localhost:8090 ✅
- **Latest commit**: c7581b0 - "docs: update checklist with system theme detection"
- **Dark Mode**: Fully functional with system detection and complete color consistency ✅
- **Theme Modes**: Auto (system), Light, Dark - all working perfectly ✅

## Next Sprint Planning
- Sprint 2.7 - Direct Messaging (implement MessagesPage functionality)
- Sprint 3.0 - Media attachments (images/videos in posts)
- Sprint 3.5 - Real-time features (WebSockets for notifications)
