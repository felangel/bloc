import 'package:authentication_repository/authentication_repository.dart';
import 'package:cache/cache.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const _mockFirebaseUserUid = 'mock-uid';
const _mockFirebaseUserEmail = 'mock-email';

class MockCacheClient extends Mock implements CacheClient;

class MockFirebaseAuth extends Mock implements firebase_auth.FirebaseAuth;

class MockFirebaseCore extends Mock
    with MockPlatformInterfaceMixin
    implements FirebasePlatform;

class MockFirebaseUser extends Mock implements firebase_auth.User;

class MockGoogleSignIn extends Mock implements GoogleSignIn;

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount;

class MockUserCredential extends Mock implements firebase_auth.UserCredential;

class FakeAuthCredential extends Fake implements firebase_auth.AuthCredential;

class FakeAuthProvider extends Fake implements AuthProvider;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const email = 'test@gmail.com';
  const password = 't0ps3cret42';
  const user = User(
    id: _mockFirebaseUserUid,
    email: _mockFirebaseUserEmail,
  );

  group('AuthenticationRepository', () {
    late CacheClient cache;
    late firebase_auth.FirebaseAuth firebaseAuth;
    late GoogleSignIn googleSignIn;
    late AuthenticationRepository authenticationRepository;

    setUpAll(() {
      registerFallbackValue(FakeAuthCredential());
      registerFallbackValue(FakeAuthProvider());
    });

    setUp(() {
      const options = FirebaseOptions(
        apiKey: 'apiKey',
        appId: 'appId',
        messagingSenderId: 'messagingSenderId',
        projectId: 'projectId',
      );
      final platformApp = FirebaseAppPlatform(defaultFirebaseAppName, options);
      final firebaseCore = MockFirebaseCore();

      when(() => firebaseCore.apps).thenReturn([platformApp]);
      when(firebaseCore.app).thenReturn(platformApp);
      when(
        () => firebaseCore.initializeApp(
          name: defaultFirebaseAppName,
          options: options,
        ),
      ).thenAnswer((_) async => platformApp);

      Firebase.delegatePackingProperty = firebaseCore;

      cache = MockCacheClient();
      firebaseAuth = MockFirebaseAuth();
      googleSignIn = MockGoogleSignIn();
      authenticationRepository = AuthenticationRepository(
        cache: cache,
        firebaseAuth: firebaseAuth,
        googleSignIn: googleSignIn,
      );
    });

    test('creates FirebaseAuth instance internally when not injected', () {
      expect(AuthenticationRepository.new, isNot(throwsException));
    });

    group('signUp', () {
      setUp(() {
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) => Future.syncValue(MockUserCredential()));
      });

      test('calls createUserWithEmailAndPassword', () async {
        await authenticationRepository.signUp(email: email, password: password);
        verify(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ),
        ).called(1);
      });

      test('succeeds when createUserWithEmailAndPassword succeeds', () async {
        expect(
          authenticationRepository.signUp(email: email, password: password),
          completes,
        );
      });

      test('throws SignUpWithEmailAndPasswordFailure '
          'when createUserWithEmailAndPassword throws', () async {
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(Exception());
        expect(
          authenticationRepository.signUp(email: email, password: password),
          throwsA(isA<SignUpWithEmailAndPasswordFailure>()),
        );
      });
    });

    group('loginWithGoogle', () {
      const idToken = 'id-token';

      late GoogleSignInAccount googleSignInAccount;

      setUp(() {
        googleSignInAccount = MockGoogleSignInAccount();

        // v7: `authentication` is a synchronous getter and only has an idToken.
        when(() => googleSignInAccount.authentication).thenReturn(
          const GoogleSignInAuthentication(idToken: idToken),
        );
        when(() => googleSignIn.initialize()).thenAnswer((_) async {});
        when(
          () => googleSignIn.authenticate(),
        ).thenAnswer((_) async => googleSignInAccount);
        when(
          () => firebaseAuth.signInWithCredential(any()),
        ).thenAnswer((_) => Future.syncValue(MockUserCredential()));
        when(
          () => firebaseAuth.signInWithPopup(any()),
        ).thenAnswer((_) => Future.syncValue(MockUserCredential()));
      });

      test(
        'calls initialize, authenticate, and signInWithCredential',
        () async {
          await authenticationRepository.logInWithGoogle();
          verify(() => googleSignIn.initialize()).called(1);
          verify(() => googleSignIn.authenticate()).called(1);
          verify(() => firebaseAuth.signInWithCredential(any())).called(1);
        },
      );

      test('passes the Google idToken to signInWithCredential', () async {
        await authenticationRepository.logInWithGoogle();
        final credential =
            verify(
                  () => firebaseAuth.signInWithCredential(captureAny()),
                ).captured.single
                as firebase_auth.OAuthCredential;
        expect(credential.idToken, equals(idToken));
        expect(credential.providerId, equals('google.com'));
      });

      test('only initializes GoogleSignIn once across logins', () async {
        await authenticationRepository.logInWithGoogle();
        await authenticationRepository.logInWithGoogle();
        verify(() => googleSignIn.initialize()).called(1);
        verify(() => googleSignIn.authenticate()).called(2);
      });

      test('retries initialize on the next login if it failed', () async {
        var initializeCalls = 0;
        when(() => googleSignIn.initialize()).thenAnswer((_) async {
          if (initializeCalls++ == 0) throw Exception('init failed');
        });

        await expectLater(
          authenticationRepository.logInWithGoogle(),
          throwsA(isA<LogInWithGoogleFailure>()),
        );
        await expectLater(
          authenticationRepository.logInWithGoogle(),
          completes,
        );

        verify(() => googleSignIn.initialize()).called(2);
        verify(() => googleSignIn.authenticate()).called(1);
      });

      test('succeeds when authenticate succeeds', () {
        expect(authenticationRepository.logInWithGoogle(), completes);
      });

      test(
        'throws LogInWithGoogleFailure when the user cancels sign in',
        () async {
          when(() => googleSignIn.authenticate()).thenThrow(
            const GoogleSignInException(
              code: GoogleSignInExceptionCode.canceled,
            ),
          );
          await expectLater(
            authenticationRepository.logInWithGoogle(),
            throwsA(
              isA<LogInWithGoogleFailure>().having(
                (f) => f.message,
                'message',
                'Sign in was cancelled.',
              ),
            ),
          );
          verifyNever(() => firebaseAuth.signInWithCredential(any()));
        },
      );

      test(
        'throws LogInWithGoogleFailure with the description '
        'when authenticate throws another GoogleSignInException',
        () async {
          when(() => googleSignIn.authenticate()).thenThrow(
            const GoogleSignInException(
              code: GoogleSignInExceptionCode.clientConfigurationError,
              description: 'bad config',
            ),
          );
          await expectLater(
            authenticationRepository.logInWithGoogle(),
            throwsA(
              isA<LogInWithGoogleFailure>().having(
                (f) => f.message,
                'message',
                'bad config',
              ),
            ),
          );
        },
      );

      test('throws LogInWithGoogleFailure when exception occurs', () async {
        when(
          () => firebaseAuth.signInWithCredential(any()),
        ).thenThrow(Exception());
        expect(
          authenticationRepository.logInWithGoogle(),
          throwsA(isA<LogInWithGoogleFailure>()),
        );
      });

      group('on web', () {
        setUp(() => authenticationRepository.isWeb = true);

        test(
          'calls signInWithPopup only, without GoogleSignIn '
          'or signInWithCredential',
          () async {
            await expectLater(
              authenticationRepository.logInWithGoogle(),
              completes,
            );
            verify(() => firebaseAuth.signInWithPopup(any())).called(1);
            verifyNever(() => googleSignIn.initialize());
            verifyNever(() => googleSignIn.authenticate());
            verifyNever(() => firebaseAuth.signInWithCredential(any()));
          },
        );

        test(
          'throws LogInWithGoogleFailure when signInWithPopup throws '
          'FirebaseAuthException',
          () async {
            when(() => firebaseAuth.signInWithPopup(any())).thenThrow(
              firebase_auth.FirebaseAuthException(code: 'popup-closed-by-user'),
            );
            await expectLater(
              authenticationRepository.logInWithGoogle(),
              throwsA(isA<LogInWithGoogleFailure>()),
            );
          },
        );
      });
    });

    group('logInWithEmailAndPassword', () {
      setUp(() {
        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) => Future.syncValue(MockUserCredential()));
      });

      test('calls signInWithEmailAndPassword', () async {
        await authenticationRepository.logInWithEmailAndPassword(
          email: email,
          password: password,
        );
        verify(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: email,
            password: password,
          ),
        ).called(1);
      });

      test('succeeds when signInWithEmailAndPassword succeeds', () async {
        expect(
          authenticationRepository.logInWithEmailAndPassword(
            email: email,
            password: password,
          ),
          completes,
        );
      });

      test('throws LogInWithEmailAndPasswordFailure '
          'when signInWithEmailAndPassword throws', () async {
        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(Exception());
        expect(
          authenticationRepository.logInWithEmailAndPassword(
            email: email,
            password: password,
          ),
          throwsA(isA<LogInWithEmailAndPasswordFailure>()),
        );
      });
    });

    group('logOut', () {
      setUp(() {
        when(() => firebaseAuth.signOut()).thenAnswer((_) async {});
        when(() => googleSignIn.signOut()).thenAnswer((_) async {});
      });

      test('calls signOut', () async {
        await authenticationRepository.logOut();
        verify(() => firebaseAuth.signOut()).called(1);
        verify(() => googleSignIn.signOut()).called(1);
      });

      test('does not call GoogleSignIn.signOut on web', () async {
        authenticationRepository.isWeb = true;
        await authenticationRepository.logOut();
        verify(() => firebaseAuth.signOut()).called(1);
        verifyNever(() => googleSignIn.signOut());
      });

      test('throws LogOutFailure when signOut throws', () async {
        when(() => firebaseAuth.signOut()).thenThrow(Exception());
        expect(
          authenticationRepository.logOut(),
          throwsA(isA<LogOutFailure>()),
        );
      });
    });

    group('user', () {
      test('emits User.empty when firebase user is null', () async {
        when(
          () => firebaseAuth.authStateChanges(),
        ).thenAnswer((_) => Stream.value(null));
        await expectLater(
          authenticationRepository.user,
          emitsInOrder(const <User>[User.empty]),
        );
      });

      test('emits User when firebase user is not null', () async {
        final firebaseUser = MockFirebaseUser();
        when(() => firebaseUser.uid).thenReturn(_mockFirebaseUserUid);
        when(() => firebaseUser.email).thenReturn(_mockFirebaseUserEmail);
        when(() => firebaseUser.photoURL).thenReturn(null);
        when(
          () => firebaseAuth.authStateChanges(),
        ).thenAnswer((_) => Stream.value(firebaseUser));
        await expectLater(
          authenticationRepository.user,
          emitsInOrder(const <User>[user]),
        );
        verify(
          () => cache.write(
            key: AuthenticationRepository.userCacheKey,
            value: user,
          ),
        ).called(1);
      });
    });

    group('currentUser', () {
      test('returns User.empty when cached user is null', () {
        when(
          () => cache.read(key: AuthenticationRepository.userCacheKey),
        ).thenReturn(null);
        expect(
          authenticationRepository.currentUser,
          equals(User.empty),
        );
      });

      test('returns User when cached user is not null', () async {
        when(
          () => cache.read<User>(key: AuthenticationRepository.userCacheKey),
        ).thenReturn(user);
        expect(authenticationRepository.currentUser, equals(user));
      });
    });
  });
}
