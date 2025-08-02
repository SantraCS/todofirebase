import 'package:flutter/material.dart';
import 'todo_model.dart';
import 'todo_service.dart';

class TodoScreen extends StatefulWidget {
  @override
  _TodoScreenState createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TodoService _todoService = TodoService();
  final TextEditingController _titleController = TextEditingController();

  void _showAddTodoDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.add_task, color: Colors.blue, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'Create New Task',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                TextField(
                  controller: _titleController,
                  autofocus: true,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Whats  next??',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),


                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.blue, width: 2),
                    ),


                    contentPadding: EdgeInsets.all(16),
                  ),
                ),


                SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _titleController.clear();
                      },
                      child: Text('Cancel', style: TextStyle(color: Colors.grey[600], fontSize: 16),),
                    ),

                    SizedBox(width: 12),

                    ElevatedButton.icon(
                      onPressed: () {

                        if (_titleController.text.trim().isNotEmpty) {
                          _addTodo();
                          Navigator.pop(context);
                        }
                      },

                      icon: Icon(Icons.check, size: 18),
                      label: Text('Add Task'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),),
                  ],

                ),
              ],),
          ),);
      },);
  }

  void _addTodo() async {
    try {
      await _todoService.addTodo(_titleController.text.trim());
      _titleController.clear();
      _showFeedback(' Task added...', Colors.green);
    } catch (e) {
      _showFeedback(' Couldn\'t add the task. Try again?', Colors.red);
    }
  }

  void _toggleTodoStatus(Todo todo) async {

    try {
      await _todoService.updateTodoStatus(todo.id, !todo.status);

      if (!todo.status) {
        _showFeedback('Task completed!', Colors.green);
      }
    }
    catch (e) {
      _showFeedback(
        ' something went wrong. Please try again.',
        Colors.orange,
      );
    }
  }

  void _deleteTodo(Todo todo) async {

    try {
      await _todoService.deleteTodo(todo.id);
      _showFeedback('Task removed successfully', Colors.blue);
    }
    catch (e) {
      _showFeedback('Couldn\'t delete the task. Please try again.', Colors.red);
    }
  }

  void _showFeedback(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: 16)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _confirmDelete(Todo todo) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Remove Task?'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Are you sure you want to remove this task?'),

              SizedBox(height: 12),

              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"${todo.title}"',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Keep It', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                _deleteTodo(todo);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              child: Text('Remove'),
            ),
          ],
        );},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'My Tasks',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: false,
      ),
      body: StreamBuilder<List<Todo>>(
        stream: _todoService.getTodos(),
        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  SizedBox(height: 16),
                  Text('Something went wrong', style: TextStyle(fontSize: 18, color: Colors.grey[600]),),

                  SizedBox(height: 8),

                  Text('Please check your connection and try again', style: TextStyle(fontSize: 14, color: Colors.grey[500]),),


                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  CircularProgressIndicator(color: Colors.blue),
                  SizedBox(height: 16),
                  Text('Loading your tasks...', style: TextStyle(color: Colors.grey[600]),),

                ],
              ),
            );
          }

          final todos = snapshot.data ?? [];

          if (todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.task_alt, size: 64, color: Colors.blue[300],),

                  ),


                  SizedBox(height: 24),
                  Text('No tasks yet!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.grey[700],),),


                  SizedBox(height: 12),

                  Text('Tap the + button below to create your  task',
                    style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                    textAlign: TextAlign.center,),

                  SizedBox(height: 8),

                  Text('You\'ve got this! 💪', style: TextStyle(fontSize: 14, color: Colors.blue[400]),),

                ],
              ),
            );
          }

          final completedCount = todos.where((todo) => todo.status).length;

          return Column(
            children: [

              if (todos.isNotEmpty)
                Container(
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [

                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      Icon(Icons.analytics_outlined, color: Colors.blue),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('Progress: $completedCount of ${todos.length} completed',

                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500,),),
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${((completedCount / todos.length) * 100).round()}%',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontWeight: FontWeight.bold,
                          ),),),
                    ],
                  ),

                ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],),

                      child: ListTile(
                        contentPadding: EdgeInsets.all(16),
                        leading: GestureDetector(
                          onTap: () => _toggleTodoStatus(todo),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: todo.status
                                    ? Colors.green
                                    : Colors.grey[400]!,
                                width: 2,
                              ),
                              color: todo.status
                                  ? Colors.green
                                  : Colors.transparent,
                            ),
                            child: todo.status
                                ? Icon(Icons.check, size: 16, color: Colors.white,) : null,

                          ),
                        ),
                        title: Text(todo.title, style: TextStyle(
                          fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: todo.status
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,

                            color: todo.status
                                ? Colors.grey[500]
                                : Colors.black87,
                          ),),

                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            children: [

                              Icon(Icons.schedule, size: 14, color: Colors.grey[500],),

                              SizedBox(width: 4),
                              Text('${todo.createdAt.day}/${todo.createdAt.month}/${todo.createdAt.year}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),),

                              if (todo.status) ...[
                                SizedBox(width: 12),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  child: Text('Done', style: TextStyle(fontSize: 10, color: Colors.green[700], fontWeight: FontWeight.w500,),),

                                ),
                              ],
                            ],
                          ),
                        ),
                        trailing: IconButton(
                          onPressed: () => _confirmDelete(todo),
                          icon: Icon(Icons.more_vert, color: Colors.grey[400]),
                        ),
                        onLongPress: () => _confirmDelete(todo),
                      ),);
                  },
                ),),
            ],);
        },
      ),


      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTodoDialog,
        icon: Icon(Icons.add),
        label: Text('Add Task'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }
}
