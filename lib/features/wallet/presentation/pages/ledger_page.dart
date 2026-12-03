import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../../../core/utils/money.dart';

class LedgerPage extends StatefulWidget {
  const LedgerPage({super.key});
  @override
  State<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends State<LedgerPage> {
  DateTime? month;
  late Stream<WalletSummary> stream = context
      .read<WalletRepository>()
      .watchSummary();
  void select(DateTime? date) {
    final repo = context.read<WalletRepository>();
    setState(() {
      month = date;
      stream = date == null ? repo.watchSummary() : repo.watchMonth(date);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Libro de movimientos'),actions:[IconButton(tooltip:'Papelera',onPressed:()=>context.push('/trash'),icon:const Icon(Icons.delete_outline))]),
    body: Column(
      children: [
        ListTile(
          title: Text(
            month == null
                ? 'Todos los meses'
                : 'Mes: ${month!.month}/${month!.year}',
          ),
          trailing: Wrap(
            children: [
              IconButton(
                tooltip: 'Elegir mes',
                icon: const Icon(Icons.calendar_month),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: month ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null && mounted) select(date);
                },
              ),
              IconButton(
                tooltip: 'Todos los meses',
                onPressed: () => select(null),
                icon: const Icon(Icons.clear),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<WalletSummary>(
            stream: stream,
            builder: (c, s) {
              if (s.hasError) {
                return const Center(
                  child: Text('No se pudieron leer los movimientos.'),
                );
              }
              if (!s.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final rows = s.data!.movements;
              if (rows.isEmpty) {
                return const Center(
                  child: Text('Sin movimientos en este periodo'),
                );
              }
              return ListView.builder(
                itemCount: rows.length,
                itemBuilder: (c, i) => ListTile(
                  key: ValueKey(rows[i].id),
                  title: Text(rows[i].description),
                  subtitle: Text(rows[i].category),
                  trailing: Text(MoneyFormat.cents(rows[i].cents)),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
