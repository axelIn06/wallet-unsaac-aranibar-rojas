import '../bloc/movements_bloc.dart';
import '../bloc/movements_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/movement.dart';
import '../../domain/repositories/wallet_repository.dart';

class TrashPage extends StatefulWidget {
  const TrashPage({super.key});
  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  late final stream = context.read<WalletRepository>().watchTrash();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Papelera')),
    body: StreamBuilder<List<Movement>>(
      stream: stream,
      builder: (c, s) {
        if (s.hasError) {
          return const Center(child: Text('No se pudo leer la papelera.'));
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final rows = s.data!;
        if (rows.isEmpty) {
          return const Center(child: Text('La papelera está vacía.'));
        }
        return ListView.builder(
          itemCount: rows.length,
          itemBuilder: (c, i) => ListTile(
            key: ValueKey(rows[i].id),
            title: Text(rows[i].description),
            subtitle: Text(rows[i].id),
            trailing: IconButton(
              tooltip: "Restaurar",
              icon: const Icon(Icons.restore),
              onPressed: () => context.read<MovementsBloc>().add(
                MovementRestored(rows[i].id),
              ),
            ),
          ),
        );
      },
    ),
  );
}
