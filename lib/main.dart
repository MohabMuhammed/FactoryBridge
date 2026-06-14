import 'package:flutter/material.dart';
import 'services/route_observer.dart';
import 'loading.dart';
import 'login.dart';
import 'signup.dart';
import 'selectusr.dart';
import 'user_profile_form.dart';
import 'brand_home.dart';
import 'factory_home.dart';
import 'reviews_details_screen.dart';
import 'factory_dashboard.dart';
import 'factory_active_orders_screen.dart';
import 'done_orders.dart';
import 'settings_screen.dart';
import 'profile_details.dart';
import 'factory_product_setup.dart';
import 'category_result.dart';
import 'all_factories_screen.dart';
import 'forgot_password.dart';
import 'reset_password.dart';
import 'factory_view.dart';
import 'models/factory_listing_model.dart';
import 'privacy_security_screen.dart';
import 'notifications_screen.dart';
import 'active_requests_screen.dart';
import 'incoming_order_requests_screen.dart';
import 'favorites_screen.dart';
import 'chat_list_screen.dart';
import 'chat_conversation_screen.dart';
import 'models/chat_models.dart';
import 'deals_screen.dart';
import 'admin_dashboard_screen.dart';
import 'brand_order_tracking_screen.dart';
import 'payment_screen.dart';
import 'change_password_screen.dart';
import 'Legal_Screen.dart';
import 'verify_email_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FactoryBridge',
      theme: ThemeData(useMaterial3: true),
      navigatorObservers: [routeObserver],
      initialRoute: LoadingScreen.routeName,
      routes: {
        LoadingScreen.routeName: (_) => const LoadingScreen(),
        SelectUserScreen.routeName: (_) => const SelectUserScreen(),
        SignupScreen.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return SignupScreen(selectedUserType: args);
        },
        LoginScreen.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return LoginScreen(userType: args);
        },
        UserProfileForm.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return UserProfileForm(userType: args ?? 'brand');
        },
        BrandHomeScreen.routeName: (_) => const BrandHomeScreen(),
        FactoryHomeScreen.routeName: (_) => const FactoryHomeScreen(),
        FactoryProductSetupScreen.routeName: (_) =>
            const FactoryProductSetupScreen(),
        FactoryDashboardScreen.routeName: (_) => const FactoryDashboardScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
        ProfileDetails.routeName: (_) => const ProfileDetails(),
        FavoritesScreen.routeName: (_) => const FavoritesScreen(),
        ChatListScreen.routeName: (_) => const ChatListScreen(),
        ChatConversationScreen.routeName: (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as ChatConversationModel?;
          return ChatConversationScreen(conversation: args!);
        },
        CategoryResultsScreen.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return CategoryResultsScreen(categoryName: args ?? 'Category');
        },
        AllFactoriesScreen.routeName: (_) => const AllFactoriesScreen(),
        FactoryViewScreen.routeName: (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as FactoryListingModel?;
          return FactoryViewScreen(
            factory: args!,
            // Pass the products from args directly here:
            factoryProducts:
                const [], // If the variable name in the Model is products and not factoryProducts,
            // change args.factoryProducts to args.products
          );
        },
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),
        PrivacySecurityScreen.routeName: (_) => const PrivacySecurityScreen(),
        AdminDashboardScreen.routeName: (_) => const AdminDashboardScreen(),
        NotificationsScreen.routeName: (_) => const NotificationsScreen(),
        IncomingRequestsScreen.routeName: (_) => const IncomingRequestsScreen(),
        IncomingOrderRequestsScreen.routeName: (_) =>
            const IncomingOrderRequestsScreen(),
        ReviewsDetailsScreen.routeName: (_) => const ReviewsDetailsScreen(),
        FactoryActiveOrdersScreen.routeName: (_) =>
            const FactoryActiveOrdersScreen(),
        DoneOrdersScreen.routeName: (_) => const DoneOrdersScreen(),
        BrandOrderTrackingScreen.routeName: (_) =>
            const BrandOrderTrackingScreen(),
        '/deals': (_) => const DealsScreen(),
        '/payment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          if (args is Map<String, dynamic> && args.containsKey('isRemaining')) {
            return PaymentScreen(
              contract: args['contract'] as Map<String, dynamic>,
              isRemaining: args['isRemaining'] as bool,
            );
          }
          return PaymentScreen(contract: args as Map<String, dynamic>);
        },
        LegalScreen.routeName: (_) => const LegalScreen(),

        '/change-password': (context) => const ChangePasswordScreen(),
        VerifyEmailScreen.routeName: (_) => const VerifyEmailScreen(),

      },
    );
  }
}
