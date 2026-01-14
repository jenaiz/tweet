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
- **Commits**: 6f1a7e1 (bottom nav), a755780 (themes)

## Current Status
- **Backend**: Running on localhost:8000 ✅
- **Frontend**: Running on localhost:8090 ✅
- **Latest commit**: 88d1c63 - "fix: dark mode colors in post detail, reply dialog, and user profile"
- **Dark Mode**: Fully functional in all screens ✅

## Next Sprint Planning
- Sprint 2.7 - Direct Messaging (implement MessagesPage functionality)
- Sprint 3.0 - Media attachments (images/videos in posts)
- Sprint 3.5 - Real-time features (WebSockets for notifications)
