import 'package:flutter/material.dart';
import '../../domain/entities/movement.dart';

class MovementEditor extends StatefulWidget {
  const MovementEditor(this.movement, {super.key, this.isNew = false});
  final bool isNew;
  final Movement movement;
  @override
  State<MovementEditor> createState() => _MovementEditorState();
}

class _MovementEditorState extends State<MovementEditor> {
  final _form = GlobalKey<FormState>();
  late String category = widget.movement.category;
  late MovementType type = widget.movement.type;
  late DateTime date = widget.movement.date;
  late String title = widget.movement.description;
  late String amount = (widget.movement.cents / 100).toStringAsFixed(2);

  int? cents(String input) {
    final parts = input.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(parts)) return null;
    final digits = parts.split('.');
    return int.parse(digits.first) * 100 +
        (digits.length == 1 ? 0 : int.parse(digits.last.padRight(2, '0')));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isNew ? 'Nuevo movimiento' : 'Editar movimiento'),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: title,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Título'),
              onChanged: (value) => title = value.trim(),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Escribe un título' : null,
            ),
            TextFormField(
              initialValue: amount,
              decoration: const InputDecoration(labelText: 'Monto en soles'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (value) => amount = value,
              validator: (value) => (cents(value ?? '') ?? 0) > 0
                  ? null
                  : 'Usa un monto positivo con hasta dos decimales',
            ),
            TextFormField(
              initialValue: category,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Categoría'),
              onChanged: (v) => category = v.trim(),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Escribe una categoría' : null,
            ),
            DropdownButtonFormField<MovementType>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(
                  value: MovementType.income,
                  child: Text('Ingreso'),
                ),
                DropdownMenuItem(
                  value: MovementType.expense,
                  child: Text('Egreso'),
                ),
              ],
              onChanged: (v) => setState(() => type = v!),
            ),
            TextButton.icon(
              icon: const Icon(Icons.calendar_month),
              label: Text(
                MaterialLocalizations.of(context).formatShortDate(date),
              ),
              onPressed: () async {
                final result = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2200),
                );
                if (result != null && mounted) setState(() => date = result);
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(
              context,
              widget.movement.copyWith(
                description: title,
                category: category,
                date: date,
                type: type,
                cents: cents(amount)!,
              ),
            );
          }
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}
