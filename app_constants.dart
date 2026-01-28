class AppConstants {
  // App Information
  static const String appName = 'CLICKS';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Secure messaging with end-to-end encryption';
  
  // Support Information
  static const String supportEmail = 'walid22334olid@gmail.com';
  static const String facebookSupport = 'Waalid21';
  static const String supportSubject = 'Support Request - CLICKS App';
  
  // Encryption
  static const String encryptionAlgorithm = 'AES-256-GCM';
  static const int encryptionKeyLength = 256;
  static const String keyStorageKey = 'user_encryption_key';
  
  // Message Settings
  static const int maxMessageLength = 10000;
  static const int maxGroupMembers = 256;
  static const int maxChannelSubscribers = 100000;
  
  // Media Settings
  static const int maxImageSizeMB = 10;
  static const int maxVideoSizeMB = 100;
  static const int maxFileSizeMB = 50;
  static const int maxVoiceMessageDurationSeconds = 300; // 5 minutes
  
  // Self-Destruct Timers (in seconds)
  static const List<int> selfDestructTimers = [
    10,      // 10 seconds
    30,      // 30 seconds
    60,      // 1 minute
    300,     // 5 minutes
    3600,    // 1 hour
    86400,   // 24 hours
    604800,  // 7 days
  ];
  
  // Story/Status Settings
  static const int storyDurationSeconds = 24 * 3600; // 24 hours
  static const int maxStoryDurationSeconds = 30;
  
  // WebRTC Settings
  static const List<Map<String, String>> iceServers = [
    {'url': 'stun:stun.l.google.com:19302'},
    {'url': 'stun:stun1.l.google.com:19302'},
    {'url': 'stun:stun2.l.google.com:19302'},
  ];
  
  // Pagination
  static const int messagesPerPage = 50;
  static const int contactsPerPage = 50;
  static const int chatsPerPage = 30;
  
  // Cache Settings
  static const int imageCacheMaxAge = 7; // days
  static const int maxCachedImages = 200;
  
  // Notification Settings
  static const String notificationChannelId = 'clicks_messages';
  static const String notificationChannelName = 'Messages';
  static const String notificationChannelDescription = 'New message notifications';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String groupsCollection = 'groups';
  static const String channelsCollection = 'channels';
  static const String storiesCollection = 'stories';
  static const String callsCollection = 'calls';
  static const String contactsCollection = 'contacts';
  
  // Storage Paths
  static const String profilePicturesPath = 'profile_pictures';
  static const String chatMediaPath = 'chat_media';
  static const String voiceMessagesPath = 'voice_messages';
  static const String storiesPath = 'stories';
  static const String groupIconsPath = 'group_icons';
  static const String channelIconsPath = 'channel_icons';
  
  // User Status
  static const String statusOnline = 'online';
  static const String statusOffline = 'offline';
  static const String statusAway = 'away';
  static const String statusTyping = 'typing';
  
  // Message Types
  static const String messageTypeText = 'text';
  static const String messageTypeImage = 'image';
  static const String messageTypeVideo = 'video';
  static const String messageTypeAudio = 'audio';
  static const String messageTypeVoice = 'voice';
  static const String messageTypeFile = 'file';
  static const String messageTypeLocation = 'location';
  static const String messageTypeSticker = 'sticker';
  static const String messageTypeContact = 'contact';
  
  // Call Types
  static const String callTypeVoice = 'voice';
  static const String callTypeVideo = 'video';
  
  // Call Status
  static const String callStatusRinging = 'ringing';
  static const String callStatusAnswered = 'answered';
  static const String callStatusEnded = 'ended';
  static const String callStatusMissed = 'missed';
  static const String callStatusRejected = 'rejected';
  
  // Privacy Settings
  static const String privacyEveryone = 'everyone';
  static const String privacyContacts = 'contacts';
  static const String privacyNobody = 'nobody';
  
  // Error Messages
  static const String errorNetworkUnavailable = 'No internet connection';
  static const String errorAuthFailed = 'Authentication failed';
  static const String errorMessageSendFailed = 'Failed to send message';
  static const String errorMediaUploadFailed = 'Failed to upload media';
  static const String errorCallFailed = 'Call connection failed';
  
  // Success Messages
  static const String successMessageSent = 'Message sent';
  static const String successProfileUpdated = 'Profile updated';
  static const String successGroupCreated = 'Group created';
  static const String successChannelCreated = 'Channel created';
}
