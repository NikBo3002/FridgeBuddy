import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ingredient_model.dart';

class FridgeService {
  final CollectionReference fridgeCollection =
      FirebaseFirestore.instance.collection('fridge');

  Future<void> addIngredient(String userId, String section, String name, String expirationDate,
      String additionalInfo, String? icon) async {
    await fridgeCollection
        .doc(userId)
        .collection(section)
        .add({
          'name': name,
          'expirationDate': expirationDate,
          'additionalInfo': additionalInfo,
          'icon': icon,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  Future<void> deleteIngredient(String userId, String section, String documentId) async {
    await fridgeCollection
        .doc(userId)
        .collection(section)
        .doc(documentId)
        .delete();
  }

  Future<void> updateIngredient(String userId, String section, String documentId, Ingredient updatedIngredient) async {
    await fridgeCollection
        .doc(userId)
        .collection(section)
        .doc(documentId)
        .update(updatedIngredient.toJson());
  }

  Stream<QuerySnapshot> getIngredients(String userId, String section) {
    return fridgeCollection
        .doc(userId)
        .collection(section)
        .orderBy('expirationDate', descending: false) 
        .snapshots();
  }
}