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

  test('Puerta · un layout solo exporta sus páginas, y una página, nada', () {
    expectRuleArchitecture('Puerta', FlutterArchitecture.door(files));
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
    // Una página que exporta sus vistas, y un layout que exporta las suyas: de
    // un layout solo salen sus páginas.
    expect(
      FlutterArchitecture.door([
        file(
          'lib/interface/pages/project_detail/project_detail_page.dart',
          "export 'views/views_project_detail.dart';",
        ),
        file(
          'lib/interface/layouts/home/home_layout.dart',
          "export 'pages/pages_home.dart';\n"
              "export 'views/views_home.dart';",
        ),
        file(
          'lib/interface/layouts/home/pages/pages_home.dart',
          "export 'projects/projects_page_home.dart';",
        ),
        file(
          'lib/interface/layouts/home/pages/projects/projects_page_home.dart',
          "export 'views/views_projects_home.dart';",
        ),
      ]),
      {
        'Puerta · lib/interface/pages/project_detail/project_detail_page.dart · lib/interface/pages/project_detail/views/views_project_detail.dart',
        'Puerta · lib/interface/layouts/home/home_layout.dart · lib/interface/layouts/home/views/views_home.dart',
        'Puerta · lib/interface/layouts/home/pages/projects/projects_page_home.dart · lib/interface/layouts/home/pages/projects/views/views_projects_home.dart',
      },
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
    // Un componente que entra por el barril de `shared/`: usa otro componente,
    // y eso puede; un ayudante, un injection y un texto, no. Un campo suyo que
    // se llama como un texto es suyo, y una palabra en una cadena no es un
    // nombre.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/texts/texts_component_shared.dart',
          'class TextsComponentShared {}',
        ),
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          "String shortDate(DateTime date) => '';",
        ),
        file(
          'lib/interface/shared/injections/x/x_injection_shared.dart',
          'final xInjectionProvider = Provider((ref) => 1);',
        ),
        file(
          'lib/interface/shared/texts/x/x_text_shared.dart',
          "const texts = {'a': 'b'};\nconst titleTextShared = 'a';",
        ),
        file(
          'lib/interface/pages/editor/components/x/x_component_editor.dart',
          "import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';\n"
              'class XComponentEditor {\n'
              '  const XComponentEditor(this.texts);\n'
              '  final TextsComponentShared texts;\n'
              "  final hint = 'shortDate';\n"
              '  void build() {\n'
              "    print('\${shortDate(now)}');\n"
              '    print(xInjectionProvider);\n'
              '    print(titleTextShared);\n'
              '  }\n'
              '}',
        ),
      ]),
      {
        'Independiente · lib/interface/pages/editor/components/x/x_component_editor.dart:7 · helpers · shortDate',
        'Independiente · lib/interface/pages/editor/components/x/x_component_editor.dart:8 · injections · xInjectionProvider',
        'Independiente · lib/interface/pages/editor/components/x/x_component_editor.dart:9 · texts · titleTextShared',
      },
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
