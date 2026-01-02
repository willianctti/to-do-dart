import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:postgres/postgres.dart';
import 'package:to_do_dart/task_model.dart';

void main() async {
  final conn = await Connection.open(
    Endpoint(
      host: 'localhost',
      database: 'todo_db',
      username: 'postgres',
      password: '',
    ),
    settings: ConnectionSettings(sslMode: SslMode.disable),
  );

  final router = Router();

  router.get('/tasks', (Request request) async {
    final result = await conn.execute('SELECT id, title, done FROM tasks');
    final tasks = result.map((row) {
      return Task(
        id: row[0] as int,
        title: row[1] as String,
        done: row[2] as bool,
      ).toMap();
    }).toList();

    return Response.ok(
      jsonEncode(tasks),
      headers: {'Content-Type': 'application/json'},
    );
  });

  router.post('/tasks', (Request request) async {
    final payload = jsonDecode(await request.readAsString());

    //criando um objeto task a partir do que veio na requisição
    final task = Task(title: payload['title']);

    final result = await conn.execute(
      Sql.named(
        'INSERT INTO tasks (title, done) VALUES (@title, @done) RETURNING id',
      ),
      parameters: task.toMap(),
    );

    return Response.ok(
      jsonEncode({'id': result.first[0], 'message': 'Criado'}),
    );
  });

  router.put('/tasks/<id>', (Request request, String id) async {
    final payload = jsonDecode(await request.readAsString());

    await conn.execute(
      Sql.named('UPDATE tasks SET done = @done WHERE id = @id'),
      parameters: {'id': int.parse(id), 'done': payload['done'] ?? true},
    );
    return Response.ok('status atualizado');
  });

  router.delete('/tasks/<id>', (Request request, String id) async {
    await conn.execute(
      Sql.named('DELETE FROM tasks WHERE id = @id'),
      parameters: {'id': int.parse(id)},
    );
    return Response.ok('removido');
  });

  final handler = Pipeline().addMiddleware(logRequests()).addHandler(router);
  await io.serve(handler, 'localhost', 8080);
  print('serv rodando');
}
