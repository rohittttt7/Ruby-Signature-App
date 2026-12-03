import 'app_constants.dart';

abstract final class CustomerConfig {
  static const email = 'rubyssignatures@gmail.com';
  static const telephone = '+918307401849';
  static const whatsAppNumber = '918307401849';
  static const showrooms = [
    (
      name: 'Chandigarh',
      address: 'SCO 841, NAC, Manimajra, Chandigarh',
      hours: 'Mon–Sat, 10:30 am – 8 pm',
      map: 'https://maps.app.goo.gl/F9eUv4DMckppBzqL9',
    ),
    (
      name: 'Yamunanagar',
      address: 'Shopping Arcade, Hotel Sapphire, Jagadhri Road, Yamunanagar',
      hours: 'Mon–Sat, 10 am – 7 pm',
      map: 'https://maps.app.goo.gl/XyEAwGgZScwrrdpS8',
    ),
  ];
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
    'Handcrafted Table Linen',
    'Trims & Laces',
    'Wallpapers',
    'Artefacts',
    'Gift Hampers',
    'Other Home Furnishings',
  ];
  static final products = websiteHome.resolve('/pro/');
  static final projects = websiteHome.resolve('/projects/');
  static final contact = websiteHome.resolve('/contact/');
}
