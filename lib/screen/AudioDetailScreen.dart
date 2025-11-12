import 'package:audio_service/audio_service.dart';
import 'package:mighty_meditation/screen/volume_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mighty_meditation/model/DashboardResponse.dart';
import 'package:mighty_meditation/utils/Extensions/shared_pref.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import '../component/AudioComponent.dart';
import '../main.dart';
import '../network/RestApis.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/appWidget.dart';
import '../utils/constant.dart';
import 'Auth/color_codee.dart';
import 'DashboardScreen.dart';
import 'ModernAudioPlayerUI.dart';
import 'bluethooth/DeviceName.dart';
import 'bluethooth/bluethooth_model.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Singleton audio manager to prevent conflicts
class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  AudioPlayer? _activePlayer;

  Future<void> setActivePlayer(AudioPlayer player) async {
    if (_activePlayer != null && _activePlayer != player) {
      await _activePlayer!.stop();
      print('🛑 Stopped conflicting audio player');
    }
    _activePlayer = player;
  }

  void clearActivePlayer(AudioPlayer player) {
    if (_activePlayer == player) {
      _activePlayer = null;
    }
  }
}

class AudioDetailScreen extends StatefulWidget {
  Category data;
  final bool isFromSlidingPanel;
  final bool isSeries;

  AudioDetailScreen(
      {required this.data,
        this.isFromSlidingPanel = false,
        this.isSeries = false});

  @override
  _AudioDetailScreenState createState() => _AudioDetailScreenState();
}

class _AudioDetailScreenState extends State<AudioDetailScreen>
    with WidgetsBindingObserver {
  ScrollController scrollController = ScrollController();
  int currentPage = 1;
  bool isLastPage = false;
  List<Category> seriesDataList = [];
  String? name;
  String? img;
  String? type;
  String? url;
  String? dec;
  bool _isDndEnabled = false;
  bool isDndModeEnabled = false;
  bool _isProcessingPlayPause = false;
  bool _forceStopBackgroundMusic = false;
  DateTime? _lastPlayPauseTime;
  // DND related variables
  bool _originalDndState = false;
  bool _hasDndPermission = false;
  double _originalVolume = 1.0;
  Timer? _volumeTimer;
  bool _volumeLocked = false;
  bool _shouldAutoPlay = false;
  bool _hasAutoPlayed = false;
  static const platform = MethodChannel('com.yourapp.dnd');
  static const volumeChannel = MethodChannel('com.yourapp.volume');

  // Bluetooth headphone checker
  final BluetoothHeadphoneCheck _headphoneChecker = BluetoothHeadphoneCheck();
  bool _isHeadphoneConnected = false;
  StreamSubscription? _headphoneSubscription;
  bool _isBluetoothInitialized = false;

  Category playerData = Category();
  Category? mMata;
  bool isPlayingSeries = false;
  int currentIndex = -1;
  bool isPlaying = true;
  String deviceName = "Fetching...";
  bool _isWakeLockEnabled = false;
  bool _isLoadingAudio = false;
  double _maxAllowedVolume = 0.7;
  double _originalSystemVolume = 1.0;
  Timer? _volumeCheckTimer;
  final VolumeController _volumeController = VolumeController();
  Timer? _snackbarDebounceTimer;
  bool _hasShownCompletionPopup = false;
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Stream subscriptions
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<Duration>? _positionStreamSubscription;
// Buffering related
  bool _isBuffering = false;
  double _bufferedPosition = 0.0;
  StreamSubscription<Duration>? _bufferedPositionSubscription;


  // CRITICAL: ADD THESE FOR AUDIO ROUTE MONITORING
  StreamSubscription? _audioRouteSubscription;
  StreamSubscription? _becomingNoisySubscription;
  Timer? _connectionCheckTimer;
// Add this variable at the top with other declarations
  bool _isActualDeviceConnected = false;
  bool _wasPlayingBeforeDisconnect = false;
  bool _audioWasInitialized = false;
  bool _isCheckingConnection = false;

  Future<void> _logCategoryCompletion() async {
    try {
      final url = Uri.parse('https://squaretech.info/alkylifeapp/api/category_log.php');
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      final now = DateTime.now();
      final formattedDateTime = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId.toString(),
          'category_name': playerData.name.validate(),
          'date_time': formattedDateTime,
        }),
      );

      if (response.statusCode == 200) {
        print('Category completion logged successfully');
      } else {
        print('Failed to log category completion: ${response.statusCode}');
      }
    } catch (e) {
      print('Error logging category completion: $e');
    }
  }

  Future<void> _fetchDeviceName() async {
    try {
      String name = await ApiService().getDeviceName();
      if (mounted) {
        setState(() {
          deviceName = name;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          deviceName = "Unknown";
        });
      }
    }
  }

// CRITICAL: NEW METHOD FOR AUDIO ROUTE MONITORING
  Future<void> _setupAudioRouteMonitoring() async {
    try {
      final session = await AudioSession.instance;

      // Listen for when audio becomes noisy (headphones disconnected)
      _becomingNoisySubscription = session.becomingNoisyEventStream.listen((_) {
        // ONLY handle if audio was actually initialized
        if (_audioWasInitialized && _audioPlayer.playing) {
          print('🔊 CRITICAL: Audio becoming noisy - headphones disconnected!');
          _handleHeadphoneDisconnection();
        }
      });

      // Also monitor device changes
      _audioRouteSubscription = session.devicesChangedEventStream.listen((event) {
        print('🎧 Audio devices changed');
        _checkAudioRoute();
      });

      // Start periodic connection check as backup
      _connectionCheckTimer = Timer.periodic(Duration(seconds: 2), (_) {
        if (!_isCheckingConnection && _audioWasInitialized) {
          _checkConnectionStatus();
        }
      });

      print('✅ Audio route monitoring setup complete');
    } catch (e) {
      print('❌ Error setting up audio route monitoring: $e');
    }
  }

  // CRITICAL: NEW METHOD TO CHECK AUDIO ROUTE
  Future<void> _checkAudioRoute() async {
    if (_isCheckingConnection) return;
    _isCheckingConnection = true;

    try {
      final session = await AudioSession.instance;
      final config = await session.configuration;

      // Check if still using Bluetooth
      bool hasBluetoothRoute = config!.avAudioSessionCategoryOptions!
          .contains(AVAudioSessionCategoryOptions.allowBluetooth);

      // ONLY trigger disconnection if audio was actually initialized and playing
      if (!hasBluetoothRoute && _audioPlayer.playing && _audioWasInitialized) {
        print('⚠️ Lost Bluetooth route while playing');
        _handleHeadphoneDisconnection();
      }
    } catch (e) {
      print('Error checking audio route: $e');
    } finally {
      _isCheckingConnection = false;
    }
  }

  // CRITICAL: NEW METHOD TO CHECK CONNECTION STATUS
  Future<void> _checkConnectionStatus() async {
    if (_isCheckingConnection || !_audioWasInitialized) return;
    _isCheckingConnection = true;

    try {
      await _headphoneChecker.refreshConnectionStatus();
      bool isConnected = _headphoneChecker.isZebronicsConnected;

      // ONLY handle disconnection if audio was actually playing
      if (!isConnected && _audioPlayer.playing && _audioWasInitialized) {
        print('⚠️ Device disconnected detected via periodic check');
        _handleHeadphoneDisconnection();
      } else if (isConnected != _isHeadphoneConnected) {
        if (mounted) {
          setState(() {
            _isHeadphoneConnected = isConnected;
          });
        }
      }
    } catch (e) {
      print('Error in periodic connection check: $e');
    } finally {
      _isCheckingConnection = false;
    }
  }

  Future<void> _handleHeadphoneDisconnection() async {
    print('🚨 HEADPHONE DISCONNECTION DETECTED!');

    try {
      // Store if we were playing before disconnection
      final wasActuallyPlaying = _audioPlayer.playing;

      if (wasActuallyPlaying) {
        _wasPlayingBeforeDisconnect = true;
        await _audioPlayer.stop();
        await _audioPlayer.seek(Duration.zero);
        appStore.setPlay(false);

        print('   Audio was playing - marked for reconnect autoplay');
      } else if (_audioWasInitialized) {
        // Audio was loaded but paused - should still autoplay on reconnect
        _wasPlayingBeforeDisconnect = true;
        print('   Audio was initialized - marked for reconnect autoplay');
      }

      // DON'T reset _audioWasInitialized - we need it for reconnection

      if (mounted) {
        setState(() {
          _isHeadphoneConnected = false;
          _isPlaying = false;
        });

        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.headset_off, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('AlkySoul disconnected - Audio stopped'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error handling disconnection: $e');
    }
  }

  // DND Methods
  Future<void> _checkDndPermission() async {
    try {
      final notificationPermission = await Permission.accessNotificationPolicy.status;

      if (notificationPermission != PermissionStatus.granted) {
        final result = await Permission.accessNotificationPolicy.request();
        if (mounted) {
          setState(() {
            _hasDndPermission = result == PermissionStatus.granted;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _hasDndPermission = true;
          });
        }
      }

      if (_hasDndPermission) {
        try {
          final result = await platform.invokeMethod('checkDndPermission');
          if (mounted) {
            setState(() {
              _hasDndPermission = result as bool;
            });
          }
        } catch (e) {
          print('Method channel check failed: $e');
        }
      }

      if (!_hasDndPermission) {
        await _requestDndPermission();
      }
    } catch (e) {
      print('Error checking DND permission: $e');
      if (mounted) {
        setState(() {
          _hasDndPermission = false;
        });
      }
    }
  }

  Future<void> _requestDndPermission() async {
    try {
      await platform.invokeMethod('requestDndPermission');
      await _checkDndPermission();
    } catch (e) {
      print('Method channel DND request failed: $e');

      try {
        final result = await Permission.accessNotificationPolicy.request();
        setState(() {
          _hasDndPermission = result == PermissionStatus.granted;
        });

        if (!_hasDndPermission) {
          _showDndPermissionDialog();
        }
      } catch (permissionError) {
        print('Permission handler failed: $permissionError');
        _showDndPermissionDialog();
      }
    }
  }

  void _showDndPermissionDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('DND Permission Required'),
          content: Text(
            'To provide you with an uninterrupted meditation experience, please grant "Do Not Disturb access" permission in Settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _enableDnd() async {
    print('🔧 Attempting to enable DND...');

    if (!_hasDndPermission) {
      await _checkDndPermission();
      if (!_hasDndPermission) {
        return;
      }
    }

    try {
      try {
        _originalDndState = await platform.invokeMethod('getDndState');
      } catch (e) {
        _originalDndState = false;
      }

      await platform.invokeMethod('enableDnd', {
        'mode': 'alarms',
        'allowMedia': true,
        'allowSystem': false,
        'allowAlarms': true,
        'allowCalls': false,
        'allowMessages': false,
        'allowNotifications': false,
      });

      if (mounted) {
        setState(() {
          _isDndEnabled = true;
        });
      }

      print('✅ DND ENABLED');
    } catch (e) {
      print('❌ Error enabling DND: $e');
      if (mounted) {
        setState(() {
          _isDndEnabled = false;
        });
      }
    }
  }

  Future<void> _disableDnd() async {
    if (!_hasDndPermission || !_isDndEnabled) return;

    try {
      print('🔧 Disabling DND and restoring volume...');



      // Small delay to ensure volume is restored
      await Future.delayed(Duration(milliseconds: 200));

      // Then disable DND
      if (_originalDndState) {
        await platform.invokeMethod('enableDnd', {
          'mode': 'normal',
          'allowMedia': true,
          'allowSystem': true,
          'allowAlarms': true,
          'allowCalls': true,
          'allowMessages': true,
          'allowNotifications': true,
        });
      } else {
        await platform.invokeMethod('disableDnd');
      }

      setState(() {
        _isDndEnabled = false;
      });

      print('✅ DND disabled and volume restored');
    } catch (e) {
      print('❌ Error disabling DND: $e');
      setState(() {
        _isDndEnabled = false;
      });
    }
  }

  Future<void> _stopAudioAndCleanup() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.seek(Duration.zero);
      appStore.clearPlayList();
      appStore.setPlay(false);
      removeKey(TEST);
      print('Audio stopped and cleanup completed');
    } catch (e) {
      print('Error stopping audio: $e');
    }
  }





  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _enableWakeLock();
    _initializeAudioSession();

    // CRITICAL: Force stop background music IMMEDIATELY
    _forceStopBackgroundMusic = true;
    _stopBackgroundMusicImmediately();

    // Reset ALL flags
    _shouldAutoPlay = true;
    _hasAutoPlayed = false;
    _audioWasInitialized = false;
    _wasPlayingBeforeDisconnect = false;
    _isBuffering = false;
    _isProcessingPlayPause = false;

    _setupAudioRouteMonitoring();

    playerData = widget.data;
    appStore.isFavSeries = widget.isSeries;

    _initializeApp();

    if (mDetailInterstitialAds == '1') loadInterstitialAds();
    WidgetsBinding.instance.addObserver(this);
  }
  Future<void> _stopBackgroundMusicImmediately() async {
    try {
      print('🛑 FORCING BACKGROUND MUSIC STOP');

      // Check if background music is actually playing
      if (audioPlayer.playing) {
        print('   Background music IS playing - stopping now');
        await audioPlayer.stop();
        await audioPlayer.seek(Duration.zero);
        await Future.delayed(Duration(milliseconds: 300));
        print('   ✅ Background music stopped');
      } else {
        print('   Background music not playing');
      }
    } catch (e) {
      print('   ⚠️ Error stopping background music: $e');
    }
  }

// 4. REPLACE YOUR _initializeApp WITH THIS FIXED VERSION:
  Future<void> _initializeApp() async {
    try {
      print('📱 === INITIALIZATION START ===');

      // STEP 1: Force stop background music FIRST
      await _stopBackgroundMusicImmediately();

      print('📱 Step 1: Initializing DND...');
      await _initializeDnd();

      print('🎧 Step 2: Initializing Bluetooth...');
      if (!_isBluetoothInitialized) {
        await _initializeHeadphoneCheck();
        _isBluetoothInitialized = true;

        // Extended wait for Bluetooth stabilization
        print('⏳ Waiting for Bluetooth to stabilize...');
        await Future.delayed(Duration(seconds: 4));

        // Multiple verification attempts
        bool connected = false;
        for (int attempt = 1; attempt <= 6; attempt++) {
          print('🔍 Connection check $attempt/6');
          await _headphoneChecker.refreshConnectionStatus();
          await Future.delayed(Duration(milliseconds: 600));

          connected = await _verifyDeviceConnection();
          if (connected) {
            print('✅ Device CONFIRMED on attempt $attempt');
            break;
          }
        }

        // Update UI
        if (mounted) {
          setState(() {
            _isHeadphoneConnected = connected;
            _isActualDeviceConnected = connected;
          });
        }

        // AUTOPLAY IF CONNECTED
        if (connected) {
          print('🎵 DEVICE CONNECTED - PREPARING AUTOPLAY');

          // Extra safety check
          await _stopBackgroundMusicImmediately();
          await Future.delayed(Duration(milliseconds: 500));

          // Trigger autoplay
          await _triggerAutoPlay();
        } else {
          print('⚠️ Device not connected');
        }
      }

      _fetchDeviceName();
      _setupAudioListeners();
      _setupAudioCompletionListener();
      await init();

      print('✅ === INITIALIZATION COMPLETE ===');
    } catch (e) {
      print('❌ Init error: $e');
    }
  }
  void _handleTrackCompletion() {
    if (!_hasShownCompletionPopup) {
      _hasShownCompletionPopup = true;
      _showWaterChargeSuccessPopup();
    }
  }
  Future<void> _triggerAutoPlay() async {
    try {
      print('🎵 === TRIGGER AUTOPLAY START ===');

      // Verify device is still connected
      if (!_headphoneChecker.isZebronicsConnected) {
        print('❌ Device not connected, aborting autoplay');
        return;
      }

      // Configure audio session
      final session = await AudioSession.instance;
      await session.configure(AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
        AVAudioSessionCategoryOptions.allowBluetooth |
        AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
      await session.setActive(true);

      // Setup audio manager
      await AudioManager().setActivePlayer(_audioPlayer);

      // Setup playlist
      appStore.clearPlayList();
      appStore.addPlayListItem(playerData);

      // Load and play audio
      if (playerData.url != null && playerData.url!.isNotEmpty) {
        print('🎵 Loading audio: ${playerData.url}');

        await _audioPlayer.setUrl(playerData.url!);
        await _audioPlayer.setLoopMode(LoopMode.one);
        await _audioPlayer.setVolume(1.0);

        // Start playback
        await _audioPlayer.play();

        // Update all flags
        _audioWasInitialized = true;
        _hasAutoPlayed = true;
        appStore.setPlay(true);
        setValue(TEST, playerData.id);

        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
        }

        print('✅ AUTOPLAY SUCCESSFUL');
      } else {
        print('❌ No audio URL available');
        throw Exception('No audio URL available');
      }

      print('🎵 === TRIGGER AUTOPLAY END ===');
    } catch (e) {
      print('❌ Autoplay failed: $e');
      // Reset flags on failure
      _audioWasInitialized = false;
      _hasAutoPlayed = false;

      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    }
  }

  Future<void> _startAudioWithConditions() async {
    try {
      print('🎵 Auto-play starting...');

      // Quick device check
      if (!_headphoneChecker.isZebronicsConnected) {
        print('❌ Device not connected for auto-play');
        return;
      }

      // Enable DND silently
      if (!_isDndEnabled) {
        _enableDnd(); // Don't await
      }

      // Configure audio session quickly
      final session = await AudioSession.instance;
      await session.configure(AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
        AVAudioSessionCategoryOptions.allowBluetooth |
        AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
      session.setActive(true); // Don't await

      // Setup audio
      await AudioManager().setActivePlayer(_audioPlayer);
      appStore.clearPlayList();
      appStore.addPlayListItem(playerData);

      if (playerData.url != null && playerData.url!.isNotEmpty) {
        // Fast load and play
        await _audioPlayer.setUrl(playerData.url!);
        await _audioPlayer.setLoopMode(LoopMode.one);
        await _audioPlayer.setVolume(1.0);
        await _audioPlayer.play();

        appStore.setPlay(true);
        setValue(TEST, playerData.id);
        _audioWasInitialized = true;

        if (mounted) setState(() {});

        print('✅ Auto-play successful');
      }
    } catch (e) {
      print('❌ Auto-play failed: $e');
    }
  }

// Helper method for consistent error messaging
  void _showDeviceNotConnectedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Ionicons.warning_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text('Please connect AlkySoul device to play audio'),
            ),
          ],
        ),
        backgroundColor: GopalCode.errorColor,
        duration: Duration(seconds: 3),
      ),
    );
  }


  Future<void> _initializeAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
        AVAudioSessionCategoryOptions.allowBluetooth |
        AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.audibilityEnforced,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));

      await session.setActive(true);
      print('✅ Audio session configured');
    } catch (e) {
      print('❌ Error configuring audio session: $e');
    }
  }

  void _setupAudioListeners() {
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        final isNowPlaying = state.playing;
        final isNowBuffering = state.processingState == ProcessingState.buffering ||
            state.processingState == ProcessingState.loading;

        // Update states
        if (_isPlaying != isNowPlaying) {
          setState(() {
            _isPlaying = isNowPlaying;
          });
          appStore.setPlay(isNowPlaying);
        }

        // Handle buffering separately to prevent interruption
        if (_isBuffering != isNowBuffering) {
          setState(() {
            _isBuffering = isNowBuffering;
          });

          // If buffering ended and should be playing, ensure playback continues
          if (!isNowBuffering && _isPlaying && !_audioPlayer.playing) {
            _audioPlayer.play();
          }
        }

        if (state.processingState == ProcessingState.completed) {
          _handleTrackCompletion();
        }
      }
    });
    // Duration listener
    _durationSubscription = _audioPlayer.durationStream.listen((duration) {
      if (mounted && duration != null) {
        setState(() {
          _duration = duration;
        });
      }
    });

    // Position listener
    _positionStreamSubscription = _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });
  }

  Future<void> _enableWakeLock() async {
    try {
      if (!_isWakeLockEnabled) {
        await WakelockPlus.enable();
        setState(() {
          _isWakeLockEnabled = true;
        });
      }
    } catch (e) {
      print('Error enabling wake lock: $e');
    }
  }

  Future<void> _disableWakeLock() async {
    try {
      if (_isWakeLockEnabled) {
        await WakelockPlus.disable();
        setState(() {
          _isWakeLockEnabled = false;
        });
      }
    } catch (e) {
      print('Error disabling wake lock: $e');
    }
  }

  Future<void> _initializeDnd() async {
    try {
      print('📱 Initializing DND and Volume Control...');

      await _checkDndPermission();

      if (_hasDndPermission) {
        await _enableDnd();

        // Start volume monitoring with UI callback
        await _volumeController.startMonitoring(
          targetVolume: 0.7,
          onVolumeViolation: _showVolumeSnackbar,
        );

        print('✅ DND and Volume Control initialized');
      }
    } catch (e) {
      print('❌ DND initialization failed: $e');
    }
  }

// Add new snackbar method with debouncing:
  void _showVolumeSnackbar(String message) {
    // Cancel any pending snackbar
    _snackbarDebounceTimer?.cancel();

    // Debounce snackbar to prevent spam
    _snackbarDebounceTimer = Timer(Duration(milliseconds: 500), () {
      if (!mounted) return;

      // Don't show if buffering
      if (_isBuffering) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.volume_down, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: GopalCode.accentColor.withOpacity(0.9),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).size.height * 0.15,
              left: 20,
              right: 20
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          // Prevent audio interruption
          action: null,
        ),
      );
    });
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        if (_hasDndPermission && !_isDndEnabled) {
          _enableDnd();
        }
        _enableWakeLock();
        if (_isBluetoothInitialized) {
          _verifyDeviceConnection();
        }
        break;

      case AppLifecycleState.paused:
        _disableWakeLock();
        break;

      case AppLifecycleState.inactive:
        break;

      case AppLifecycleState.detached:
        break;

      default:
        break;
    }
  }
  Future<void> _initializeHeadphoneCheck() async {
    print('🎧 === BLUETOOTH INIT START ===');

    try {
      await _headphoneChecker.initialize();
      await Future.delayed(Duration(milliseconds: 2000));

      bool actuallyConnected = await _verifyDeviceConnection();
      print('📊 Initial connection: $actuallyConnected');

      if (mounted) {
        setState(() {
          _isHeadphoneConnected = actuallyConnected;
          _isActualDeviceConnected = actuallyConnected;
        });
      }

      // Stream listener for connection changes
      _headphoneSubscription = _headphoneChecker.zebronicStatusStream.listen((isConnected) async {
        print('📡 Bluetooth event: $isConnected');

        await Future.delayed(Duration(milliseconds: 600));
        bool verified = await _verifyDeviceConnection();

        if (mounted && _isActualDeviceConnected != verified) {
          setState(() {
            _isHeadphoneConnected = verified;
            _isActualDeviceConnected = verified;
          });

          // ========== CONNECTION DETECTED ==========
          if (verified) {
            print('✅ DEVICE CONNECTED');

            // Stop any background music
            await _stopBackgroundMusicImmediately();
            await Future.delayed(Duration(milliseconds: 500));

            // SIMPLIFIED AUTOPLAY LOGIC
            bool shouldAutoplay = false;
            String reason = "";

            if (!_audioWasInitialized) {
              // Fresh connection - never played before
              shouldAutoplay = true;
              reason = "FRESH_CONNECTION";
            } else if (_wasPlayingBeforeDisconnect) {
              // Was playing/loaded before disconnect - always autoplay
              shouldAutoplay = true;
              reason = "RECONNECT_AUTOPLAY";
            }

            print('🎵 Autoplay decision: $shouldAutoplay ($reason)');

            if (shouldAutoplay) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.bluetooth_connected, color: Colors.white),
                      SizedBox(width: 12),
                      Text('AlkySoul connected'),
                    ],
                  ),
                  backgroundColor: GopalCode.accentColor,
                  duration: Duration(seconds: 1),
                ),
              );

              await Future.delayed(Duration(milliseconds: 400));

              // Execute autoplay
              if (reason == "RECONNECT_AUTOPLAY" && _audioWasInitialized) {
                // Try to resume existing audio
                try {
                  print('   Attempting to resume existing audio...');
                  await _audioPlayer.play();

                  if (mounted) {
                    setState(() {
                      _isPlaying = true;
                    });
                  }
                  appStore.setPlay(true);

                  print('   ✅ Successfully resumed');
                } catch (e) {
                  print('   ⚠️ Resume failed, reinitializing: $e');
                  // Reset flags and reinitialize
                  _audioWasInitialized = false;
                  _hasAutoPlayed = false;
                  await _triggerAutoPlay();
                }
              } else {
                // Fresh initialization
                await _triggerAutoPlay();
              }

              // Reset the reconnect flag after successful autoplay
              _wasPlayingBeforeDisconnect = false;
            }
          }
          // ========== DISCONNECTION ==========
          else {
            print('⚠️ DEVICE DISCONNECTED');
            _handleHeadphoneDisconnection();
          }
        }
      });

      print('✅ Bluetooth monitoring active');
    } catch (e) {
      print('❌ Bluetooth init error: $e');
      if (mounted) {
        setState(() {
          _isHeadphoneConnected = false;
          _isActualDeviceConnected = false;
        });
      }
    }
  }


// Add this method to get buffering percentage:
  double get bufferingPercentage {
    if (_duration.inMilliseconds == 0) return 0;
    return (_bufferedPosition / _duration.inMilliseconds) * 100;
  }

// Add this method to check if enough buffered:
  bool get hasEnoughBuffer {
    if (_duration.inMilliseconds == 0) return false;
    // Consider buffered if we have at least 5 seconds ahead
    return (_bufferedPosition - _position.inMilliseconds) > 5000;
  }


  Future<void> init() async {
    if (!mounted) return;

    for (int i = 0; i < appStore.playListForNavigation.length; i++) {
      if (appStore.playListForNavigation[i].id == playerData.id) {
        playerData = appStore.playListForNavigation[i];
        currentIndex = i;
        index = i;
        break;
      }
    }

    name = playerData.name;
    img = playerData.image;
    type = playerData.type;
    mMata = playerData;
    dec = playerData.description!;

    if (type == SOURCE_TYPE_SERIES) {
      await getSeriesData();
    }

    print('✅ Data initialized');
  }

  Future<void> getSeriesData() async {
    if (!mounted) return;

    appStore.setLoading(true);
    await getChapter(id: playerData.id.toInt(), page: currentPage)
        .then((res) async {
      if (!mounted) return;
      appStore.setLoading(false);
      isLastPage = false;
      if (currentPage == 1) {
        seriesDataList.clear();
      }
      seriesDataList.addAll(res);
      removeKey(TEST);
      setState(() {});
    }).catchError((e) {
      if (!mounted) return;
      isLastPage = true;
      toast(e.toString());
      appStore.setLoading(false);
    });
  }

  Future<void> getAudio() async {
    if (!mounted) return;

    _hasShownCompletionPopup = false;

    bool actuallyConnected = await _verifyDeviceConnection();

    if (!actuallyConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Ionicons.bluetooth_outline, color: Colors.white),
              SizedBox(width: 12),
              Text('Please connect AlkySoul device'),
            ],
          ),
          backgroundColor: GopalCode.errorColor,
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_isDndEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('DND mode required'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await _startAudioWithConditions();
  }
  Future<void> _startAudioQuick() async {
    try {
      // Quick connection check
      if (!_headphoneChecker.isZebronicsConnected) {
        _showDeviceNotConnectedMessage();
        return;
      }

      // Quick DND enable if needed
      if (!_isDndEnabled) {
        _enableDnd(); // Don't await, let it run in background
      }

      // Setup audio player
      await AudioManager().setActivePlayer(_audioPlayer);

      // Quick session activation
      final session = await AudioSession.instance;
      session.setActive(true); // Don't await

      // Setup playlist
      appStore.clearPlayList();
      appStore.addPlayListItem(playerData);

      // Fast audio start
      if (playerData.url != null && playerData.url!.isNotEmpty) {
        final audioSource = AudioSource.uri(
          Uri.parse(playerData.url!),
          tag: MediaItem(
            id: playerData.id.toString(),
            title: playerData.name ?? 'Meditation',
            artist: playerData.categoryName ?? 'AlkySoul',
          ),
        );

        // Start loading and playing simultaneously
        _audioPlayer.setAudioSource(audioSource, preload: false);
        _audioPlayer.setLoopMode(LoopMode.one);
        _audioPlayer.setVolume(1.0);

        // Play immediately
        await _audioPlayer.play();

        appStore.setPlay(true);
        setValue(TEST, playerData.id);
        _audioWasInitialized = true;

        print('✅ Quick audio start successful');
      }
    } catch (e) {
      print('❌ Quick start failed: $e');
    }
  }

  @override
  void dispose() {
    print('🧹 Disposing AudioDetailScreen...');

    // Stop volume monitoring FIRST


    // Cancel all timers
    _volumeCheckTimer?.cancel();
    _volumeTimer?.cancel();
    _connectionCheckTimer?.cancel();
    _snackbarDebounceTimer?.cancel();
    _connectionCheckTimer?.cancel();
    _audioRouteSubscription?.cancel();
    _becomingNoisySubscription?.cancel();
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionStreamSubscription?.cancel();
    _bufferedPositionSubscription?.cancel();
    _headphoneSubscription?.cancel();

    // Audio cleanup
    AudioManager().clearActivePlayer(_audioPlayer);
    _audioPlayer.dispose();
    _stopAudioAndCleanup();

    // DND cleanup
    _disableDnd();

    // Wake lock cleanup
    _disableWakeLock();

    WidgetsBinding.instance.removeObserver(this);

    // Interstitial ads
    if (mDetailInterstitialAds == '1') {
      if (mAdDetailShowCount < int.parse(adsInterval)) {
        mAdDetailShowCount++;
      } else {
        mAdDetailShowCount = 0;
        showInterstitialAds();
      }
    }

    print('✅ AudioDetailScreen disposed');
    super.dispose();
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }
  Future<void> _handlePlayPauseUltraFast() async {
    // Simple debounce
    final now = DateTime.now();
    if (_lastPlayPauseTime != null &&
        now.difference(_lastPlayPauseTime!).inMilliseconds < 200) {
      return;
    }
    _lastPlayPauseTime = now;

    try {
      // Quick haptic feedback
      HapticFeedback.lightImpact();

      // Check device connection first
      if (!_headphoneChecker.isZebronicsConnected) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connect AlkySoul device first'),
            backgroundColor: GopalCode.errorColor,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      // CRITICAL FIX: Check if audio URL is loaded in the player
      final hasAudioSource = _audioPlayer.audioSource != null;

      // Only initialize if NO audio source exists
      if (!hasAudioSource || playerData.url == null) {
        await _initializeAndPlay();
        return;
      }

      // Simple toggle based on actual player state
      if (_audioPlayer.playing) {
        // PAUSE
        await _audioPlayer.pause();
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
        }
        appStore.setPlay(false);
        print('⏸️ Audio paused');
      } else {
        // PLAY/RESUME
        await _audioPlayer.play();
        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
        }
        appStore.setPlay(true);
        print('▶️ Audio playing');
      }
    } catch (e) {
      print('❌ Play/pause error: $e');
      // Fallback - try to sync state with actual player state
      if (mounted) {
        setState(() {
          _isPlaying = _audioPlayer.playing;
        });
        appStore.setPlay(_audioPlayer.playing);
      }
    }
  }

// New simplified initialization method
  Future<void> _initializeAndPlay() async {
    try {
      if (_isLoadingAudio) return;
      _isLoadingAudio = true;

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 12),
                Text('Loading audio...'),
              ],
            ),
            backgroundColor: GopalCode.accentColor,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Setup audio session
      final session = await AudioSession.instance;
      await session.configure(AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
        AVAudioSessionCategoryOptions.allowBluetooth |
        AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
      await session.setActive(true);

      // Setup audio player
      await AudioManager().setActivePlayer(_audioPlayer);
      appStore.clearPlayList();
      appStore.addPlayListItem(playerData);

      // Load and play
      await _audioPlayer.setUrl(playerData.url!);
      await _audioPlayer.setLoopMode(LoopMode.one);
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play();

      // Update all states
      _audioWasInitialized = true;
      _hasAutoPlayed = true;
      appStore.setPlay(true);
      setValue(TEST, playerData.id);

      if (mounted) {
        setState(() {
          _isPlaying = true;
        });
      }

      print('✅ Audio initialized and playing');
    } catch (e) {
      print('❌ Failed to initialize audio: $e');
      _audioWasInitialized = false;
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    } finally {
      _isLoadingAudio = false;
    }
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _stopAudioAndCleanup();
        await _disableDnd();
        await _disableWakeLock();
        return true;
      },
      child: Scaffold(
        backgroundColor: GopalCode.backgroundColor,
        body: Stack(  // ← WRAP WITH STACK
          children: [
            // Your existing UI (ModernAudioPlayerUI)
            StreamBuilder<PlayerState>(
              stream: _audioPlayer.playerStateStream,
              builder: (context, snapshot) {
                return ModernAudioPlayerUI(
                  playerData: playerData,
                  isHeadphoneConnected: _isHeadphoneConnected,
                  isDndEnabled: _isDndEnabled,
                  isPlaying: _isPlaying,
                  position: _position,
                  duration: _duration,
                  audioPlayer: _audioPlayer,
                  onClose: () async {
                    await _stopAudioAndCleanup();
                    await _disableDnd();
                    await _disableWakeLock();
                    Navigator.of(context).pop();
                  },
                  onPlayPause: _handlePlayPauseUltraFast,  // ← USE NEW METHOD
                  onFavorite: () {
                    Category mWishListModel = Category();
                    mWishListModel = playerData;
                    wishListStore.addToWishList(mWishListModel);
                    setState(() {});
                  },
                  isFavorite: wishListStore.isItemInWishlist(playerData.id.toInt()),
                  isSeries: widget.isSeries,
                );
              },
            ),

            // ← ADD BUFFERING OVERLAY HERE
            buildBufferingOverlay(),
          ],
        ),
        bottomNavigationBar: widget.isFromSlidingPanel
            ? null
            : (mDetailBannerAds == '1' ? showBannerAds() : SizedBox()),
      ),
    );
  }

  Future<bool> _verifyDeviceConnection() async {
    try {
      // Refresh the connection status
      await _headphoneChecker.refreshConnectionStatus();

      // Check if the SPECIFIC device is connected
      bool isConnected = _headphoneChecker.isZebronicsConnected;
      String? deviceId = _headphoneChecker.connectedDeviceId;

      print('🔍 Raw connection check:');
      print('   - isZebronicsConnected: $isConnected');
      print('   - connectedDeviceId: $deviceId');

      // SIMPLIFIED CHECK: Just verify device is connected and has an ID
      // Remove the strict "alkysoul" name check that was causing issues
      bool actuallyConnected = isConnected &&
          deviceId != null &&
          deviceId.isNotEmpty;

      print('   - actuallyConnected result: $actuallyConnected');

      if (mounted && _isHeadphoneConnected != actuallyConnected) {
        setState(() {
          _isHeadphoneConnected = actuallyConnected;
          _isActualDeviceConnected = actuallyConnected;
        });
        print('   - UI state updated to: $actuallyConnected');
      }

      return actuallyConnected;
    } catch (e) {
      print('❌ Error verifying device connection: $e');
      if (mounted) {
        setState(() {
          _isHeadphoneConnected = false;
          _isActualDeviceConnected = false;
        });
      }
      return false;
    }
  }
  Widget buildBufferingOverlay() {
    if (!_isBuffering) return SizedBox();

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.3),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(GopalCode.accentColor),
              ),
              SizedBox(height: 12),
              Text(
                'Buffering...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              StreamBuilder<Duration>(
                stream: _audioPlayer.bufferedPositionStream,
                builder: (context, snapshot) {
                  final buffered = snapshot.data ?? Duration.zero;
                  if (_duration.inMilliseconds > 0) {
                    final percent = (buffered.inMilliseconds / _duration.inMilliseconds * 100).clamp(0, 100);
                    return Text(
                      '${percent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    );
                  }
                  return SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _showWaterChargeSuccessPopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dialog",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: GopalCode.cardBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Water ready icon with animation
                  Container(
                    margin: EdgeInsets.only(bottom: 20),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer circle
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.shade500.withOpacity(0.2),
                          ),
                        ),

                        // Middle circle
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.shade500.withOpacity(0.4),
                          ),
                        ),

                        // Inner circle with icon
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GopalCode.cardBackgroundColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              "💧",
                              style: TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    "Water is Ready",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: GopalCode.headingTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Your drinking water has been successfully charged and is ready for use.",
                    style: TextStyle(
                      fontSize: 16,
                      color: GopalCode.descriptionTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  // Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Container(
                      width: 80,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade500.withOpacity(0.3),
                            Colors.blue.shade500,
                            Colors.blue.shade500.withOpacity(0.3),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Description text
                  Text(
                    "Positive vibrations have been infused into the water molecules through sound therapy.",
                    style: TextStyle(
                      fontSize: 14,
                      color: GopalCode.descriptionTextColor.withOpacity(0.7),
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  // Main action button
                  GestureDetector(
                    onTap: () async {
                      await _logCategoryCompletion();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => DashboardScreen()),
                            (Route<dynamic> route) => false,
                      );
                      // Navigator.of(context).pop();
                      // Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade500,
                            Colors.blue.shade500.withOpacity(0.8),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.shade500.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          "OK, Got It",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: anim1,
              curve: Curves.easeOut,
            )),
            child: child,
          ),
        );
      },
    );
  }

  void _setupAudioCompletionListener() {
    _positionStreamSubscription?.cancel();

    _positionStreamSubscription = _audioPlayer.positionStream.listen((position) {
      if (mounted && !_hasShownCompletionPopup && _isPlaying) {
        final duration = _audioPlayer.duration;

        if (duration != null && duration.inMilliseconds > 0) {
          final remainingTime = duration.inMilliseconds - position.inMilliseconds;

          if (remainingTime <= 500 && remainingTime > 0) {
            _hasShownCompletionPopup = true;

            Future.delayed(Duration(milliseconds: remainingTime), () async {
              if (mounted) {
                await _audioPlayer.pause();
                await _audioPlayer.stop();
                _showWaterChargeSuccessPopup();
              }
            });
          }
        }
      }
    });
  }








}