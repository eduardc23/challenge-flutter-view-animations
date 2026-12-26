import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/models/app_state.dart';
import '../../core/services/declarative_ui_builder.dart';

class StatePanelSheet extends StatelessWidget {
  const StatePanelSheet({super.key});

  static const double _minWidth = 160;

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      barrierColor: Colors.black12,
      builder: (_) => const StatePanelSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final builder = context.read<DeclarativeUIBuilder>();
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (_, constraints) => constraints.maxWidth < _minWidth
            ? const SizedBox.shrink()
            : SingleChildScrollView(child: builder.buildFromState(state)),
      ),
    );
  }
}
