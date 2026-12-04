import '../models/claim.dart';
import 'api_service.dart';

class ClaimService {
  static final List<Claim> _localClaims = [
    Claim(
      id: 1,
      itemId: 102,
      itemTitle: 'Trousseau de clés avec porte-clés rouge',
      itemType: 'FOUND',
      message: 'Bonjour, ce trousseau de clés m\'appartient. La clé USB contient des cours d\'informatique.',
      status: 'PENDING',
      createdAt: '2025-02-21',
      applicantEmail: 'user@findit.tn',
      applicantName: 'Amine Ben Ali',
    ),
    Claim(
      id: 2,
      itemId: 104,
      itemTitle: 'Sac à dos ordinateur portable Noir',
      itemType: 'FOUND',
      message: 'J\'ai oublié ce sac à la bibliothèque de Manouba hier soir. C\'est un sac Dell avec un sticker Linux.',
      status: 'ACCEPTED',
      createdAt: '2025-02-22',
      applicantEmail: 'user@findit.tn',
      applicantName: 'Amine Ben Ali',
    ),
  ];

  static Future<List<Claim>> getMyClaims() async {
    final email = await ApiService.getUserEmail();
    return _localClaims.where((c) => c.applicantEmail == email || email == null).toList();
  }

  static Future<Claim> createClaim({
    required int itemId,
    required String itemTitle,
    required String itemType,
    required String message,
  }) async {
    final email = await ApiService.getUserEmail();
    final name = await ApiService.getUserName();

    final claim = Claim(
      id: DateTime.now().millisecondsSinceEpoch,
      itemId: itemId,
      itemTitle: itemTitle,
      itemType: itemType,
      message: message,
      status: 'PENDING',
      createdAt: DateTime.now().toString().split(' ')[0],
      applicantEmail: email ?? 'moi@findit.tn',
      applicantName: name ?? 'Moi',
    );

    _localClaims.insert(0, claim);
    return claim;
  }
}
