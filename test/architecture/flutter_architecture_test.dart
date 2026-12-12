import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'flutter_architecture.dart';
import 'scan_architecture.dart';

/// **Las reglas que Kitsune para Flutter añade** a las de cualquier proyecto
/// Dart. Las tres últimas nacen sin lista de excepciones.
void main() {
  final files = ScanArchitecture.files();

  test('Dueño · el dueño va en el nombre, al final', () {
    expectRuleArchitecture('Dueño', FlutterArchitecture.owner(files));
  });

  test('Familia · una clase de una familia de Flutter acaba como ella', () {
    expectNoFaultsArchitecture('Familia', FlutterArchitecture.family(files));
  });

  test('Ajena · una pieza de una pantalla solo la usa su pantalla', () {
    expectRuleArchitecture('Ajena', FlutterArchitecture.foreign(files));
  });

  test('Nivel · lo que devuelve un widget en una vista lleva su nivel', () {
    expectRuleArchitecture('Nivel', FlutterArchitecture.level(files));
  });

  test('Pieza · una pieza privada de una vista dice su nivel', () {
    expectRuleArchitecture('Pieza', FlutterArchitecture.piece(files));
  });

  test('Parte · una parte no lee la lógica', () {
    expectRuleArchitecture('Parte', FlutterArchitecture.part(files));
  });

  test('Independiente · un componente lo recibe todo por parámetros', () {
    expectNoFaultsArchitecture(
      'Independiente',
      FlutterArchitecture.independent(files),
    );
  });

  test('Ayudante · un ayudante conoce tipos, no lee estado', () {
    expectNoFaultsArchitecture('Ayudante', FlutterArchitecture.helper(files));
  });

  test('Lógica · una lógica no conoce las piezas', () {
    expectNoFaultsArchitecture('Lógica', FlutterArchitecture.logic(files));
  });

  test('Las reglas ven lo que tienen que ver', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);

    // Un nombre sin su dueño.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart',
          'class TaskListView {}',
        ),
      ]),
      contains(
        'Dueño · lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart · TaskListView',
      ),
    );
    // Una función pública solo lleva el orden si devuelve una pieza.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'Widget badge(String text) => Text(text);\n'
              'String shortDate(DateTime date) => '
              ';',
        ),
      ]),
      {'Dueño · lib/interface/shared/helpers/x/x_helper_shared.dart · badge'},
    );
    // Una vista de otra pantalla.
    expect(
      FlutterArchitecture.foreign([
        file(
          'lib/interface/layouts/home/pages/projects/projects_page_home.dart',
          "import 'package:kitsune_task_flow/interface/pages/project_detail/views/views_project_detail.dart';",
        ),
      ]),
      hasLength(1),
    );
    // Un método de una vista sin nivel.
    expect(
      FlutterArchitecture.level([
        file(
          'lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart',
          '  Widget _list() => const SizedBox();',
        ),
      ]),
      hasLength(1),
    );
    // Una parte que lee la lógica.
    expect(
      FlutterArchitecture.part([
        file(
          'lib/interface/x.dart',
          'class _RowPartViewList extends ConsumerWidget {}',
        ),
      ]),
      hasLength(1),
    );
    // Un archivo de un componente que no lleva el nombre de su carpeta.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/pages/editor/components/notes/container/note_row_component_editor.dart',
          'class RowNotesComponentEditor {}',
        ),
        file(
          'lib/interface/pages/editor/components/notes/container/row_notes_component_editor.dart',
          'class RowNotesComponentEditor {}',
        ),
      ]),
      {
        'Dueño · lib/interface/pages/editor/components/notes/container/note_row_component_editor.dart',
      },
    );
    // En una familia de Flutter, el dueño va antes del sufijo.
    final intents = [
      file(
        'lib/interface/pages/editor/editor_page.dart',
        'class SaveSummaryEditorIntent extends Intent {}\n'
            'class SaveSummaryIntentEditor extends Intent {}\n'
            'class _RulerPainter extends CustomPainter {}',
      ),
    ];
    expect(FlutterArchitecture.family(intents), {
      'Familia · lib/interface/pages/editor/editor_page.dart · SaveSummaryIntentEditor · Intent',
    });
    expect(
      FlutterArchitecture.owner(intents),
      isNot(
        contains(
          'Dueño · lib/interface/pages/editor/editor_page.dart · SaveSummaryEditorIntent',
        ),
      ),
    );
    // Un componente que importa los textos del proyecto.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/x/x_component_shared.dart',
          "import 'package:kitsune_task_flow/interface/shared/texts/texts_shared.dart';",
        ),
      ]),
      hasLength(1),
    );
    // Un componente que importa el núcleo y lee un provider.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/x/x_component_shared.dart',
          "import 'package:kitsune_task_flow/core/core.dart';\n"
              'class XComponentShared extends ConsumerWidget {}',
        ),
      ]),
      hasLength(2),
    );
    // Un ayudante que lee estado.
    expect(
      FlutterArchitecture.helper([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'String of(WidgetRef ref) => ref.read(tasksInjectionProvider);',
        ),
      ]),
      hasLength(2),
    );
  });
}
