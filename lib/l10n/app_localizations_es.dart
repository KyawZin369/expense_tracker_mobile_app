// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Rastreador de Ingresos y Gastos';

  @override
  String get income => 'Ingreso';

  @override
  String get expense => 'Gasto';

  @override
  String get amount => 'Cantidad';

  @override
  String get description => 'Descripción';

  @override
  String get category => 'Categoría';

  @override
  String get date => 'Fecha';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get totalIncome => 'Ingreso Total';

  @override
  String get totalExpense => 'Gasto Total';

  @override
  String get balance => 'Balance';

  @override
  String get addTransaction => 'Agregar Transacción';

  @override
  String get transactions => 'Transacciones';

  @override
  String get dashboard => 'Panel';

  @override
  String get settings => 'Configuración';
}
