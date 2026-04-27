import 'package:firebase_database/firebase_database.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Contact {
  final String? id;
  final String name;
  final String phone;
  final String email;

  Contact({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  // Convert object -> JSON
  Map<String, dynamic> toJson() {
    return {"name": name, "phone": phone, "email": email};
  }

  // JSON -> Object
  factory Contact.fromJson(Map<dynamic, dynamic> json, String id) {
    return Contact(
      id: id,
      name: json["name"] ?? "",
      phone: json["phone"] ?? "",
      email: json["email"] ?? "",
    );
  }
}

class CrudServices {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // ===============================
  // CREATE CONTACT
  // ===============================
  Future<bool> createContact({
    required String userId,
    required String name,
    required String phone,
    required String email,
  }) async {
    try {
      String contactId = _db
          .child("users")
          .child(userId)
          .child("contacts")
          .push()
          .key!;

      Contact contact = Contact(
        id: contactId,
        name: name,
        phone: phone,
        email: email,
      );

      await _db
          .child("users")
          .child(userId)
          .child("contacts")
          .child(contactId)
          .set(contact.toJson());

      Fluttertoast.showToast(msg: "Contact added successfully!");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error adding contact: $e");
      return false;
    }
  }

  // ===============================
  // GET ALL CONTACTS
  // ===============================
  Future<List<Contact>> getContacts(String userId) async {
    try {
      final snapshot = await _db
          .child("users")
          .child(userId)
          .child("contacts")
          .get();

      List<Contact> contacts = [];

      if (snapshot.exists) {
        Map data = snapshot.value as Map;

        data.forEach((key, value) {
          contacts.add(Contact.fromJson(value, key));
        });
      }

      return contacts;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching contacts: $e");
      return [];
    }
  }

  // ===============================
  // STREAM CONTACTS REALTIME
  // ===============================
  Stream<List<Contact>> getContactsStream(String userId) {
    return _db.child("users").child(userId).child("contacts").onValue.map((
      event,
    ) {
      List<Contact> contacts = [];

      if (event.snapshot.exists) {
        Map data = event.snapshot.value as Map;

        data.forEach((key, value) {
          contacts.add(Contact.fromJson(value, key));
        });
      }

      return contacts;
    });
  }

  // ===============================
  // UPDATE CONTACT
  // ===============================
  Future<bool> updateContact({
    required String userId,
    required String contactId,
    required String name,
    required String phone,
    required String email,
  }) async {
    try {
      await _db
          .child("users")
          .child(userId)
          .child("contacts")
          .child(contactId)
          .update({"name": name, "phone": phone, "email": email});

      Fluttertoast.showToast(msg: "Contact updated successfully!");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error updating contact: $e");
      return false;
    }
  }

  // ===============================
  // DELETE CONTACT
  // ===============================
  Future<bool> deleteContact({
    required String userId,
    required String contactId,
  }) async {
    try {
      await _db
          .child("users")
          .child(userId)
          .child("contacts")
          .child(contactId)
          .remove();

      Fluttertoast.showToast(msg: "Contact deleted successfully!");
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error deleting contact: $e");
      return false;
    }
  }

  // ===============================
  // SEARCH CONTACT
  // ===============================
  Future<List<Contact>> searchContacts({
    required String userId,
    required String searchQuery,
  }) async {
    try {
      final contacts = await getContacts(userId);

      return contacts.where((contact) {
        return contact.name.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    } catch (e) {
      Fluttertoast.showToast(msg: "Error searching contacts: $e");
      return [];
    }
  }
}
