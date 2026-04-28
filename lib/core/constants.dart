class AppConstants {
  // App info
  static const String appName    = 'Nexora';
  static const String appTagline = 'Where Communities Come Alive';
  static const String appVersion = '1.0.0';

  // Firestore collections
  static const String usersCol    = 'users';
  static const String postsCol    = 'posts';
  static const String eventsCol   = 'events';
  static const String chatsCol    = 'chats';
  static const String messagesCol = 'messages';
  static const String storiesCol  = 'stories';
  static const String commentsCol = 'comments';
  static const String notifCol    = 'notifications';

  // Storage paths
  static const String avatarsPath = 'avatars';
  static const String postsPath   = 'post_images';
  static const String eventsPath  = 'event_images';
  static const String storiesPath = 'stories';

  // SharedPrefs keys
  static const String prefTheme   = 'app_theme';
  static const String prefOnboard = 'onboarded';
  static const String prefUserId  = 'user_id';

  // Pagination
  static const int pageSize = 15;

  // Story duration (24 hours)
  static const int storyDuration = 86400;

  // Interest tags
  static const List<String> interestTags = [
    'Technology', 'Sports', 'Music', 'Art', 'Food',
    'Travel', 'Gaming', 'Fitness', 'Photography', 'Books',
    'Movies', 'Fashion', 'Nature', 'Cooking', 'Education',
    'Business', 'Science', 'Politics', 'Volunteering', 'Pets',
  ];

  // Event categories
  static const List<String> eventCategories = [
    'Meetup', 'Workshop', 'Party', 'Sports', 'Music',
    'Art', 'Food', 'Volunteering', 'Networking', 'Other',
  ];

  // Post categories
  static const List<String> postCategories = [
    'General', 'Question', 'Event', 'Announcement',
    'Lost & Found', 'Buy/Sell', 'Hiring', 'Help Needed',
  ];
}

enum AuthStatus { unknown, authenticated, unauthenticated }
enum PostType  { text, image, event, poll }
enum EventStatus { upcoming, ongoing, completed, cancelled }
enum MessageStatus { sending, sent, delivered, read }
enum NotifType { like, comment, follow, eventInvite, message }
