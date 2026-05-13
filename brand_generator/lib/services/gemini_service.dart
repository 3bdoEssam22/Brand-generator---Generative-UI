import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/brand_identity.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyAl5sousYDDVeZic-MBCD8x31UvlqICSwY';

  Future<BrandIdentity> generateBrandIdentity(String name, String industry, String keywords) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
    );

    final prompt = '''
    You are an expert brand designer. Generate a brand identity for a company based on the following details:
    - Company Name: $name
    - Industry: $industry
    - Keywords: $keywords
    
    Return a strictly valid JSON object with EXACTLY these keys:
    - "primaryColor": A hex color code (e.g. "FF5733")
    - "secondaryColor": A hex color code (e.g. "1A1A24")
    - "backgroundColor": A hex color code (e.g. "F4F4F8")
    - "fontFamily": A Google Font name (e.g. "Roboto", "Montserrat", "Playfair Display")
    - "borderRadius": A double representing corner roundness (e.g. 8.0, 16.0, 0.0)
    - "tagline": A short, catchy 3-5 word marketing tagline or slogan for the brand
    ''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final jsonResponse = jsonDecode(response.text ?? '{}');
      return BrandIdentity.fromJson(jsonResponse);
    } catch (e) {
      throw Exception('Failed to generate brand identity: $e');
    }
  }
}
