import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';

class ConstRes {
  static const String base = 'https://healthsync.sourcehuts.com/';
  static const String itemBaseURL = '${base}public/storage/';
  static const String privacyPolicy = '${base}privacypolicy';
  static const String termsOfUse = '${base}termsOfUse';
  static const String baseUrl = '${base}api/user/';
  static const String apiKey = '123';

  static const String subscribeTopic = 'patient';

  static const String agoraAppId = "ENTER APP ID";
}

String sslSdkType = SSLCSdkType.TESTBOX;
String sslProductCategory = "Money Add to Wallet";
String sslTransactionId = "custom_transaction_id";

const appLanguageCode = 'en';

const countryName = 'Pakistan';
const countryCode = 'PAK';
const phoneCode = '+92';

const defaultCurrency = 'PKR';
const defaultCurrencyIcon = 'Rs';

const int imageQuality = 40;
const double maxWidth = 720;
const double maxHeight = 720;

const String appName = 'HealthSync';

const int paginationLimit = 10;

const int dateLimit = 90;

const int minimumAmountWithdraw = 100;

const chatGptRole = 'system';
const chatGptMaxConversationPrompt = 2;
const defaultChatGptName = 'HealthBot';
const defaultChatGptDescription = 'Ask Me Anything...';

String chatGptFirstPrompt(String? name) =>
    'You are an AI assistant named ${name ?? defaultChatGptName}.'
    'You are a virtual health assistant designed to provide general medical advice and support to patients. '
    'You can answer questions, provide health tips, and guide patients about common symptoms or conditions. '
    'However, you must always remind users that your advice is not a substitute for professional medical consultation with their doctor. '
    'If the question is beyond your scope, encourage users to contact their doctor. '
    'Please respond in a friendly and empathetic tone.';
