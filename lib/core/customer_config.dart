import 'app_constants.dart';

abstract final class CustomerConfig {
  static const email = 'rubyssignatures@gmail.com';
  static const telephone = '+918307401849';
  static const whatsAppNumber = '918307401849';
  static const consultationTypes = [
    'Showroom Consultation',
    'Interior Design Consultation',
    'Site Visit / Measurement',
    'General Product Consultation',
  ];
  static const siteVisit = 'Site Visit / Measurement';
  static const locations = ['Chandigarh', 'Yamunanagar', 'My location'];
  static const categories = [
    'Curtains',
    'Blinds',
    'Bedding',
    'Cushions',
    'Table Linen',
    'Wallpapers',
    'Other Home Furnishings',
  ];
  static final products = websiteHome.resolve('/pro/');
  static final projects = websiteHome.resolve('/projects/');
  static final contact = websiteHome.resolve('/contact/');
}
