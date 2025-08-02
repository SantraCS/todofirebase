import 'package:cloud_firestore/cloud_firestore.dart';
import 'todo_model.dart';

class TodoService {
  CollectionReference _todosCollection =
  FirebaseFirestore.instance.collection('todos');

Future<void> addTodo(String title) async {




    try {
      await _todosCollection.add({
        'title': title,
        'status': false,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      print('Error adding todo: $e');
      throw e;
    }
  }


  Stream<List<Todo>> getTodos() {
    return _todosCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Todo.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }


  Future<void> updateTodoStatus(String id, bool status) async {
    try {
      await _todosCollection.doc(id).update({'status': status});
    } catch (e) {
      print('Error updating todo: $e');
      throw e;
    }
  }


  Future<void> deleteTodo(String id) async {
    try {
      await _todosCollection.doc(id).delete();
    } catch (e) {
      print('Error deleting todo: $e');
      throw e;
    }
  }
}