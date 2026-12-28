import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'flutter_architecture.dart';
import 'scan_architecture.dart';

/// **Las reglas que Kitsune para pantallas y Flutter añaden** a las de la
/// Base, que comprueba su herramienta (`kitsune_architecture_test.dart`). Las seis últimas nacen sin lista de excepciones.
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

  test('Componente · las piezas de un componente no llevan nivel', () {
    expectRuleArchitecture(
      'Componente',
      FlutterArchitecture.componentLevel(files),
    );
  });

  test('Principal · un nombre con el tipo de una pieza es el del archivo', () {
    expectRuleArchitecture('Principal', FlutterArchitecture.principal(files));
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

  test('Lado · ni una sub-vista pone otra, ni la vista una parte', () {
    expectNoFaultsArchitecture('Lado', FlutterArchitecture.sideways(files));
  });

  test('Privada · una pieza que solo usa su archivo es privada', () {
    expectNoFaultsArchitecture('Privada', FlutterArchitecture.hidden(files));
  });

  test(
    'Estático · una pieza no tiene estáticos públicos, salvo su entrada',
    () {
      expectNoFaultsArchitecture(
        'Estático',
        FlutterArchitecture.staticMember(files),
      );
    },
  );

  test(
    'Suelto · lo público suelto de una vista es una pieza o una entrada',
    () {
      expectNoFaultsArchitecture('Suelto', FlutterArchitecture.loose(files));
    },
  );

  test(
    'Vista · una vista a la que solo construye otra es su ámbito, o la pone la página',
    () {
      expectNoFaultsArchitecture(
        'Vista',
        FlutterArchitecture.builtByOne(files),
      );
    },
  );

  test('Mixin · nada se mezcla en las vistas', () {
    expectNoFaultsArchitecture('Mixin', FlutterArchitecture.mixin(files));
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
          "import '${ScanArchitecture.package}interface/pages/project_detail/views/views_project_detail.dart';",
        ),
      ]),
      hasLength(1),
    );
    // El barril de encima, que las deja salir a todos.
    expect(
      FlutterArchitecture.foreign([
        file(
          'lib/interface/pages/pages_interface.dart',
          "export 'project_detail/project_detail_page.dart';\n"
              "export 'project_detail/views/views_project_detail.dart';",
        ),
      ]),
      {
        'Ajena · lib/interface/pages/pages_interface.dart · lib/interface/pages/project_detail/views/views_project_detail.dart',
      },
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
    // El estado de una vista no es una pieza; un widget privado sin nivel, sí.
    expect(
      FlutterArchitecture.piece([
        file(
          'lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart',
          'class TaskListViewProjectDetail extends StatefulWidget {}\n'
              'class _TaskListViewProjectDetailState\n'
              '    extends State<TaskListViewProjectDetail> {}\n'
              'class _HeaderView extends StatelessWidget {}',
        ),
      ]),
      {
        'Pieza · lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart · _HeaderView',
      },
    );
    // Una pieza de un componente con nombre de nivel; `Viewport` no lo es.
    expect(
      FlutterArchitecture.componentLevel([
        file(
          'lib/interface/shared/components/cover/cover_component_shared.dart',
          'class _LazyImageView extends StatelessWidget {}\n'
              'class _ViewportFrame extends StatelessWidget {}\n'
              '  Widget _captionSubView() => const SizedBox();',
        ),
      ]),
      {
        'Componente · lib/interface/shared/components/cover/cover_component_shared.dart · _LazyImageView',
        'Componente · lib/interface/shared/components/cover/cover_component_shared.dart · _captionSubView',
      },
    );
    // Un estado con el tipo de su lógica, y dos lógicas en un archivo.
    expect(
      FlutterArchitecture.principal([
        file(
          'lib/interface/shared/logic/files/files_logic_shared.dart',
          'class FilesLogicShared {}\n'
              'class StateFilesLogicShared {}\n'
              'class StateFilesShared {}',
        ),
        file(
          'lib/interface/pages/editor/logic/catalog/catalog_logic_editor.dart',
          'class LabelsCatalogLogicEditor {}\n'
              'class CategoriesCatalogLogicEditor {}',
        ),
      ]),
      {
        'Principal · lib/interface/shared/logic/files/files_logic_shared.dart · StateFilesLogicShared',
        'Principal · lib/interface/pages/editor/logic/catalog/catalog_logic_editor.dart · LabelsCatalogLogicEditor',
        'Principal · lib/interface/pages/editor/logic/catalog/catalog_logic_editor.dart · CategoriesCatalogLogicEditor',
      },
    );
    // Un dominio que se llama como un tipo: la palabra es el concepto…
    expect(
      FlutterArchitecture.principal([
        file(
          'lib/interface/pages/editor/logic/layout/layout_logic_editor.dart',
          'class LayoutLogicEditor {}\nenum EdgeLayoutEditor { start, end }',
        ),
        file(
          'lib/interface/shared/components/page/container/sheet_fields_page_component_shared.dart',
          'class SheetFieldsPageComponentShared {}\n'
              'enum SideSheetFieldsPageShared { left, right }',
        ),
      ]),
      isEmpty,
    );
    // …pero el archivo propio de una pantalla, que no repite a su dueño, sigue
    // teniendo un solo principal.
    expect(
      FlutterArchitecture.principal([
        file(
          'lib/interface/pages/editor/editor_page.dart',
          'class EditorPage {}\nclass OtherPage {}',
        ),
        file(
          'lib/interface/pages/editor/logic/editor/editor_logic.dart',
          'class EditorLogic {}\nclass StateEditorLogic {}',
        ),
        file(
          'lib/interface/layouts/home/pages/detail/detail_page_home.dart',
          'class DetailPageHome {}\nclass OtherDetailPageHome {}',
        ),
      ]),
      {
        'Principal · lib/interface/pages/editor/editor_page.dart · OtherPage',
        'Principal · lib/interface/pages/editor/logic/editor/editor_logic.dart · StateEditorLogic',
        'Principal · lib/interface/layouts/home/pages/detail/detail_page_home.dart · OtherDetailPageHome',
      },
    );
    // La carpeta de un ayudante, y un mixin sin su dueño.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/pages/editor/helpers/link/container/address_reason_helper_editor.dart',
          'String reasonOf(String address) => address;',
        ),
        file(
          'lib/interface/pages/editor/logic/rail/container/jump_rail_logic_editor.dart',
          'mixin JumpRailLogic {}',
        ),
      ]),
      {
        'Dueño · lib/interface/pages/editor/helpers/link/container/address_reason_helper_editor.dart',
        'Dueño · lib/interface/pages/editor/logic/rail/container/jump_rail_logic_editor.dart · JumpRailLogic',
      },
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
          "import '${ScanArchitecture.package}interface/shared/texts/texts_shared.dart';",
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
          "import '${ScanArchitecture.package}interface/shared/shared_interface.dart';\n"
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
    // Lo que no hace tampoco lo hace por otro: ni un `of(context)` del
    // proyecto, ni una extensión que navega o que usa el núcleo. El tema de
    // Flutter, una extensión que no usa nada de eso y lo que da su propio
    // componente, sí.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/frame/frame_component_shared.dart',
          'class FrameComponentShared extends InheritedWidget {\n'
              '  static FrameComponentShared? of(BuildContext context) =>\n'
              '      context.dependOnInheritedWidgetOfExactType<FrameComponentShared>();\n'
              '}',
        ),
        file(
          'lib/interface/shared/components/frame/container/row_frame_component_shared.dart',
          'void build(BuildContext context) => FrameComponentShared.of(context);',
        ),
        file(
          'lib/interface/shared/extensions/go/go_extension_shared.dart',
          "import 'package:go_router/go_router.dart';\n"
              'extension GoExtensionShared on BuildContext {\n'
              '  void openAbout() {\n'
              "    goNamed('about');\n"
              '  }\n'
              '}',
        ),
        file(
          'lib/interface/shared/extensions/failure/failure_extension_shared.dart',
          "import '${ScanArchitecture.package}core/core.dart';\n"
              'extension FailureExtensionShared on BuildContext {\n'
              '  void showFailure(FailureResponseRule failure) {}\n'
              '}',
        ),
        file(
          'lib/interface/shared/extensions/tokens/tokens_extension_shared.dart',
          'extension TokensExtensionShared on BuildContext {\n'
              '  ThemeData get tokens => Theme.of(this);\n'
              '}',
        ),
        file(
          'lib/interface/shared/components/x/x_component_shared.dart',
          'void build(BuildContext context) {\n'
              '  Theme.of(context).goNamed;\n'
              '  context.tokens;\n'
              '  FrameComponentShared.of(context);\n'
              '  context.openAbout();\n'
              '  context.showFailure(failure);\n'
              '}',
        ),
      ]),
      {
        'Independiente · lib/interface/shared/components/x/x_component_shared.dart:4 · FrameComponentShared.of',
        'Independiente · lib/interface/shared/components/x/x_component_shared.dart:5 · go_router · openAbout',
        'Independiente · lib/interface/shared/components/x/x_component_shared.dart:6 · core · showFailure',
      },
    );
    // **Y se sigue la cadena hasta el final**: un `of` que llama a otro, o
    // que está en otro archivo de su componente; uno que busca un widget, que
    // da una función o que usa una extensión; una función suelta; un
    // constructor que recibe el `context`, o una clase que lo guarda; lo que se
    // hereda; y una extensión, de cualquier tipo que un componente pueda tener,
    // que llama a un `of`, que busca ella o que usa otra.
    Set<String> used(String code) => {
      for (final fault in FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/frame/frame_component_shared.dart',
          '''
class FrameComponentShared extends InheritedWidget {
  static FrameComponentShared? _find(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrameComponentShared>();

  static FrameComponentShared of(BuildContext context) => _find(context)!;

  static FrameComponentShared? above(BuildContext context) =>
      context.findAncestorWidgetOfExactType<FrameComponentShared>();

  static void Function(bool wide)? runOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrameComponentShared>()?.run;

  static bool tallOf(BuildContext context) => context.tallFrame;

  static Color colorOf(BuildContext context) => Theme.of(context).primaryColor;

  static bool byModel(BuildContext context) =>
      InheritedModel.inheritFrom<FrameComponentShared>(context)!.wide;

  factory FrameComponentShared.around(BuildContext context) =>
      FrameComponentShared(wide: of(context).wide);

  FrameComponentShared.like(BuildContext context) : wide = of(context).wide;
}

bool wideOfFrame(BuildContext context) => FrameComponentShared.of(context).wide;
''',
        ),
        file(
          'lib/interface/shared/components/frame/container/row_frame_component_shared.dart',
          '''
class RowFrameComponentShared extends StatelessWidget {
  static bool wideOf(BuildContext context) =>
      FrameComponentShared.of(context).wide;

  Widget build(BuildContext context) =>
      Text(FrameComponentShared.of(context).title);
}
''',
        ),
        file(
          'lib/interface/shared/components/frame/container/read_frame_component_shared.dart',
          '''
class ReadFrameComponentShared {
  const ReadFrameComponentShared(this.context);

  final BuildContext context;

  bool get wide => FrameComponentShared.of(context).wide;
}
''',
        ),
        file(
          'lib/interface/shared/components/frame/container/wide_frame_component_shared.dart',
          '''
mixin WideFrameComponentShared<T extends StatefulWidget> on State<T> {
  bool get wide => FrameComponentShared.of(context).wide;
}
''',
        ),
        file(
          'lib/interface/shared/components/frame/container/state_frame_component_shared.dart',
          '''
class _Base<T extends StatefulWidget> extends State<T> {
  bool get wide => FrameComponentShared.of(context).wide;
}

abstract class StateFrameComponentShared<T extends StatefulWidget>
    extends _Base<T> {}
''',
        ),
        file(
          'lib/interface/shared/extensions/link/link_extension_shared.dart',
          '''
import 'package:url_launcher/url_launcher_string.dart';
extension LinkExtensionShared on String {
  void openLink() => launchUrlString(this);
}
''',
        ),
        file(
          'lib/interface/shared/extensions/say/say_extension_shared.dart',
          '''
extension SayExtensionShared on String {
  void sayIn(BuildContext context) => context.showFailure(null);
}
''',
        ),
        file(
          'lib/core/rules/data/books/books_data_rule.dart',
          'class BooksDataRule {}',
        ),
        file(
          'lib/interface/shared/extensions/book/book_extension_shared.dart',
          '''
import '${ScanArchitecture.package}core/core.dart';
extension BookExtensionShared on BooksDataRule {
  String get label => '';
}
''',
        ),
        file(
          'lib/interface/shared/extensions/wide/wide_extension_shared.dart',
          '''
extension WideExtensionShared on BuildContext {
  bool get wideFrame => FrameComponentShared.of(this).wide;
}
''',
        ),
        file(
          'lib/interface/shared/extensions/tall/tall_extension_shared.dart',
          '''
extension TallExtensionShared on BuildContext {
  bool get tallFrame =>
      dependOnInheritedWidgetOfExactType<FrameComponentShared>()!.tall;
}
''',
        ),
        file(
          'lib/interface/shared/extensions/failure/failure_extension_shared.dart',
          '''
import '${ScanArchitecture.package}core/core.dart';
extension FailureExtensionShared on BuildContext {
  void showFailure(FailureResponseRule? failure) {}
}
''',
        ),
        file(
          'lib/interface/shared/extensions/clear/clear_extension_shared.dart',
          '''
extension ClearExtensionShared on BuildContext {
  void clearFailure() => showFailure(null);
}
''',
        ),
        file('lib/interface/shared/components/x/x_component_shared.dart', code),
      ]))
        if (fault.contains('/components/x/'))
          fault.split(' · ').skip(2).join(' · '),
    };
    for (final (call, what) in const [
      ('FrameComponentShared.of(context)', 'FrameComponentShared.of'),
      ('FrameComponentShared.above(context)', 'FrameComponentShared.above'),
      ('FrameComponentShared.runOf(context)', 'FrameComponentShared.runOf'),
      ('FrameComponentShared.tallOf(context)', 'FrameComponentShared.tallOf'),
      (
        'RowFrameComponentShared.wideOf(context)',
        'RowFrameComponentShared.wideOf',
      ),
      ('wideOfFrame(context)', 'wideOfFrame'),
      ('context.wideFrame', 'FrameComponentShared.of · wideFrame'),
      ('context.tallFrame', 'FrameComponentShared · tallFrame'),
      ('context.clearFailure()', 'core · clearFailure'),
      // Tampoco si el `context` se llama de otra forma, ni si lo busca él.
      (
        'Builder(builder: (inner) => FrameComponentShared.of(inner))',
        'FrameComponentShared.of',
      ),
      (
        'context.dependOnInheritedWidgetOfExactType<FrameComponentShared>()',
        'FrameComponentShared',
      ),
      // Sin el tipo no se sabe qué busca: hay que decirlo.
      ('context.dependOnInheritedWidgetOfExactType()', 'búsqueda sin su tipo'),
      (
        'InheritedModel.inheritFrom<FrameComponentShared>(context)',
        'FrameComponentShared',
      ),
      ('FrameComponentShared.byModel(context)', 'FrameComponentShared.byModel'),
      ('FrameComponentShared.around(context)', 'FrameComponentShared.around'),
      ('FrameComponentShared.like(context)', 'FrameComponentShared.like'),
      ('ReadFrameComponentShared(context).wide', 'ReadFrameComponentShared'),
      ("'https://x'.openLink()", 'url_launcher · openLink'),
      ("'x'.sayIn(context)", 'core · sayIn'),
    ]) {
      expect(used('Widget build(BuildContext context) => $call;'), {
        what,
      }, reason: call);
    }
    expect(
      used('class _X extends State<X> with WideFrameComponentShared<X> {}'),
      {'WideFrameComponentShared'},
    );
    expect(used('class _X extends StateFrameComponentShared<X> {}'), {
      'extends StateFrameComponentShared',
    });
    // Un `of` que solo da el tema, buscar un widget de Flutter, usar un
    // componente que lee lo suyo y un nombre que también tiene una extensión de
    // un tipo del núcleo, sí.
    for (final call in const [
      'FrameComponentShared.colorOf(context)',
      'context.findAncestorWidgetOfExactType<EditableText>()',
      'FrameComponentShared(child: RowFrameComponentShared())',
      'Text(widget.label)',
    ]) {
      expect(
        used('Widget build(BuildContext context) => $call;'),
        isEmpty,
        reason: call,
      );
    }
    // Un componente que importa el núcleo y lee un provider.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/x/x_component_shared.dart',
          "import '${ScanArchitecture.package}core/core.dart';\n"
              'class XComponentShared extends ConsumerWidget {}',
        ),
      ]),
      hasLength(2),
    );
    // De una cadena se ve lo que interpola, aunque lleve otra dentro, y nada
    // más: ni su texto, ni un comentario, ni una cadena `r'…'`.
    expect(
      RegExp(r'\w+')
          .allMatches(
            file('lib/x.dart', r"""
'a ${one.read(map['b'])} c'; // d
"e $two ${{'f': '} ${three}'}} g"; /* h */
'http://i/${four}'; r'${j}'; '\${k}';
'''
l ${five}
''';
""").codeWithoutText,
          )
          .map((match) => match.group(0)),
      ['one', 'read', 'map', 'two', 'three', 'four', 'five'],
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
    // Un ayudante no recibe un consumer: recibe una función que da la
    // decisión, y el consumer lo lee la lógica que lo llama (caso F19).
    expect(
      FlutterArchitecture.helper([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'List<int> fit(TasksConsumerRule tasks) => [];\n'
              'List<int> fill(KeepsTasksDataRule Function(int) keepsOf) => [];',
        ),
      ]),
      {
        'Ayudante · lib/interface/shared/helpers/x/x_helper_shared.dart:1 · TasksConsumerRule',
      },
    );

    // Nada va de lado: el ámbito de la forma pone el texto y sus marcas; en el
    // archivo de la vista, una sub-vista pone un ámbito, y la vista, una parte.
    // La vista sí pone sus ámbitos, y cada ámbito, lo suyo. De lo estático,
    // solo cuenta lo público de una pieza que no la construye.
    const format = 'lib/interface/pages/editor/views/format';
    const view = '$format/format_view_editor.dart';
    const text = '$format/text/text_sub_view_format_editor.dart';
    final views = [
      file(
        view,
        'class FormatViewEditor extends StatelessWidget {\n'
        '  @override\n'
        '  Widget build(BuildContext context) => TextSubViewFormatEditor();\n'
        '  Widget _barPartViewFormatEditor(\n'
        '    BuildContext context,\n'
        '  ) => ShapeSubViewFormatEditor();\n'
        '  void _tap() => ShapeSubViewFormatEditor();\n'
        '}\n'
        'Widget _a() => TextSubViewFormatEditor();\n'
        'Widget _b() => ShapeSubViewFormatEditor();\n'
        'Widget _r() => rowPartViewTextFormatEditor();\n'
        'Widget _bodySubViewFormatEditor() => ShapeSubViewFormatEditor();\n'
        'class ArgsFormatEditor {\n'
        '  Widget get _x => TextSubViewFormatEditor();\n'
        '}\n'
        'final _panels = {0: () => ShapeSubViewFormatEditor()};',
      ),
      file(
        text,
        'class TextSubViewFormatEditor extends StatelessWidget {}\n'
        'class MarksSubViewTextFormatEditor extends StatelessWidget {\n'
        '  static const List<(int, String)> gap = [];\n'
        '  static const double inner = 1;\n'
        '  static Future<void>\n'
        '      later() async {}\n'
        '  static Future<void> open(BuildContext context) =>\n'
        '      showDialog(builder: (_) => MarksSubViewTextFormatEditor._());\n'
        '}\n'
        'class _Gap {\n'
        '  static const double size = 1;\n'
        '}\n'
        'class RulerSubViewTextFormatEditor extends StatelessWidget {}\n'
        'Widget _c() => MarksSubViewTextFormatEditor();\n'
        'Widget rowPartViewTextFormatEditor() => SizedBox(width: _Gap.size);',
      ),
      file(
        '$format/shape/shape_sub_view_format_editor.dart',
        'class ShapeSubViewFormatEditor extends StatelessWidget {}\n'
            'Widget _d() => TextSubViewFormatEditor();\n'
            'final gap = MarksSubViewTextFormatEditor.gap;\n'
            'void _f(BuildContext context) => MarksSubViewTextFormatEditor.open(context);',
      ),
      file(
        'lib/interface/pages/editor/editor_page.dart',
        'Widget _e() => FormatViewEditor();',
      ),
    ];
    const shape = '$format/shape/shape_sub_view_format_editor.dart';
    expect(FlutterArchitecture.sideways(views), {
      'Lado · $shape · TextSubViewFormatEditor',
      'Lado · $shape · MarksSubViewTextFormatEditor',
      'Lado · $view · _r · rowPartViewTextFormatEditor',
      'Lado · $view · _bodySubViewFormatEditor · ShapeSubViewFormatEditor',
      // Un método de la vista con nivel es una pieza suya, aunque esté dentro
      // de la clase; `build` y otro método sin nivel son de la vista, y una
      // clase de datos o un registro, también.
      'Lado · $view · _barPartViewFormatEditor · ShapeSubViewFormatEditor',
    });
    expect(FlutterArchitecture.hidden(views), {
      'Privada · $text · RulerSubViewTextFormatEditor',
    });
    expect(FlutterArchitecture.staticMember(views), {
      'Estático · $text · MarksSubViewTextFormatEditor.gap',
      'Estático · $text · MarksSubViewTextFormatEditor.inner',
      'Estático · $text · MarksSubViewTextFormatEditor.later',
    });

    // Lo suelto de una vista: la tabla calcula dónde cae el cursor, mete sus
    // piezas en la lista de otro, pinta en un `Canvas` y guarda una constante;
    // nada de eso es una pieza. La capa devuelve un registro con
    // piezas, y la vista la pone; el diálogo abre su pieza; lo que pinta y
    // lo privado no cuentan.
    const manuscript = 'lib/interface/pages/editor/views/manuscript';
    const table = '$manuscript/table/table_sub_view_manuscript_editor.dart';
    const layer = '$manuscript/layer/layer_sub_view_manuscript_editor.dart';
    const ask = 'lib/interface/shared/dialogs/ask/ask_dialog_shared.dart';
    final loose = [
      file(
        '$manuscript/manuscript_view_editor.dart',
        'class ManuscriptViewEditor extends StatelessWidget {}\n'
            'Widget _a() => layerManuscriptEditor(1).front;',
      ),
      file(
        table,
        'class TableSubViewManuscriptEditor extends StatelessWidget {}\n'
        'Widget rowTableManuscriptEditor() => const SizedBox();\n'
        'PositionCaret? spotTableManuscriptEditor(Offset at) => null;\n'
        'void freeTableManuscriptEditor(\n'
        '  List<Widget> into, {\n'
        '  required double width,\n'
        '}) {\n'
        '  into.add(TableSubViewManuscriptEditor());\n'
        '}\n'
        'void paintTableManuscriptEditor(Canvas canvas) {}\n'
        'const double gapTableManuscriptEditor = 4;\n'
        'int widthSubViewManuscriptEditor(int cm) => cm * 2;\n'
        'final List<Widget> rowsTableManuscriptEditor = [];\n'
        'double _width(double cm) => cm * 2;\n'
        'List<Rect> _letters() => [];',
      ),
      file(
        layer,
        'class LayerSubViewManuscriptEditor extends StatelessWidget {}\n'
        '({List<Widget> behind, List<Widget> front})\n'
        'layerManuscriptEditor(double scale) => (behind: [], front: []);',
      ),
      file(
        ask,
        'Future<bool?> askDialogShared(BuildContext context) =>\n'
        '    showDialog<bool>(\n'
        '      context: context,\n'
        '      builder: (context) => const _FormSubViewAsk(),\n'
        '    );\n'
        'class _FormSubViewAsk extends StatelessWidget {}',
      ),
    ];
    expect(FlutterArchitecture.loose(loose), {
      'Suelto · $table · spotTableManuscriptEditor',
      'Suelto · $table · freeTableManuscriptEditor',
      'Suelto · $table · paintTableManuscriptEditor',
      'Suelto · $table · gapTableManuscriptEditor',
      'Suelto · $table · widthSubViewManuscriptEditor',
      'Suelto · $table · rowsTableManuscriptEditor',
    });
    // La capa cuenta en *Nada va de lado* por lo que devuelve: la tabla no la
    // pone.
    expect(
      FlutterArchitecture.sideways([
        ...loose,
        file(
          '$manuscript/table/container/cell_part_view_table_manuscript_editor.dart',
          'Widget _b() => layerManuscriptEditor(1).front;',
        ),
      ]),
      {
        'Lado · $manuscript/table/container/cell_part_view_table_manuscript_editor.dart · layerManuscriptEditor',
      },
    );

    // Un ámbito se reconoce por su sitio, no por su nombre (caso F20): los del
    // `container/` se llaman `…_view_…`, y son ámbitos. La vista los pone, y
    // ninguno pone otro.
    const plans = 'lib/interface/pages/home/views/plans';
    final cloud = file(
      '$plans/container/cloud_plans_view_home.dart',
      'class CloudPlansViewHome extends StatelessWidget {}',
    );
    final split = [
      file(
        '$plans/plans_view_home.dart',
        'class PlansViewHome extends StatelessWidget {}\n'
            'Widget _a() => CloudPlansViewHome();',
      ),
      cloud,
    ];
    expect(FlutterArchitecture.builtByOne(split), isEmpty);
    expect(
      FlutterArchitecture.sideways([
        ...split,
        file(
          '$plans/container/price_plans_view_home.dart',
          'Widget _b() => CloudPlansViewHome();',
        ),
      ]),
      {
        'Lado · $plans/container/price_plans_view_home.dart · CloudPlansViewHome',
      },
    );
    // La vista no comparte `container/` con su ámbito: detrás de un barril
    // normal los dos son vistas, y a una solo la construye la otra.
    expect(
      FlutterArchitecture.builtByOne([
        file(
          '$plans/plans_view_home.dart',
          "export 'container/section_plans_view_home.dart';",
        ),
        file(
          '$plans/container/section_plans_view_home.dart',
          'class SectionPlansViewHome extends StatelessWidget {}\n'
              'Widget _a() => CloudPlansViewHome();',
        ),
        cloud,
      ]),
      {
        'Vista · $plans/container/section_plans_view_home.dart · CloudPlansViewHome · sub-vista de quien la pone, o la pone la página',
      },
    );

    // El tipo que da la vista lo usan todas sus sub-vistas (caso F14). Si la
    // vista no lo usa, dos ámbitos comparten algo sin que ella lo ponga; y si
    // en su ámbito hay una pieza, es de ese ámbito.
    List<FileArchitecture> given({
      String view = 'final _args = ArgsFormatEditor(1);',
      String args = 'final class ArgsFormatEditor {}',
    }) => [
      file('$format/format_view_editor.dart', view),
      file('$format/args/args_format_editor.dart', args),
      file(
        '$format/table/table_format_editor.dart',
        'class TableFormatEditor extends StatelessWidget {\n'
            '  final ArgsFormatEditor args;\n'
            '}',
      ),
    ];
    const taken =
        'Lado · $format/table/table_format_editor.dart · ArgsFormatEditor';
    expect(FlutterArchitecture.sideways(given()), isEmpty);
    expect(FlutterArchitecture.sideways(given(view: 'final _a = 1;')), {taken});
    expect(
      FlutterArchitecture.sideways(
        given(
          args:
              'final class ArgsFormatEditor {}\n'
              'class BarFormatEditor extends StatelessWidget {}',
        ),
      ),
      {taken},
    );

    // Una vista a la que solo construye otra vista: la cabecera solo la pone el
    // explorador. El navegador lo pone la página, y el explorador solo usa un
    // estático suyo; la tarjeta la ponen la página y el explorador, este por un
    // constructor con nombre. Y el menú, un `mixin` del estado, no es un sitio.
    const editor = 'lib/interface/pages/editor';
    const explorer = '$editor/views/explorer/explorer_view_editor.dart';
    final built = [
      file(
        '$editor/views/header/header_view_editor.dart',
        'class HeaderViewEditor extends StatelessWidget {}',
      ),
      file(
        '$editor/views/browser/browser_view_editor.dart',
        'class BrowserViewEditor extends StatelessWidget {\n'
            '  static void openPage() {}\n'
            '}',
      ),
      file(
        '$editor/views/card/card_view_editor.dart',
        'class CardViewEditor extends StatelessWidget {\n'
            '  const CardViewEditor.small();\n'
            '}',
      ),
      file(
        explorer,
        'class ExplorerViewEditor extends StatelessWidget {}\n'
        'Widget _a() => HeaderViewEditor();\n'
        'void _b() => BrowserViewEditor.openPage();\n'
        'Widget _c() => CardViewEditor.small();\n'
        'class _D extends State<X> with NodeMenuViewEditor<X> {}',
      ),
      file(
        '$editor/views/node_menu/node_menu_view_editor.dart',
        'mixin NodeMenuViewEditor<T extends StatefulWidget> on State<T> {}',
      ),
      file(
        '$editor/editor_page.dart',
        'Widget _e() => BrowserViewEditor();\n'
            'Widget _f() => CardViewEditor();\n'
            'Widget _g() => ExplorerViewEditor();',
      ),
    ];
    expect(FlutterArchitecture.builtByOne(built), {
      'Vista · $explorer · HeaderViewEditor · sub-vista de quien la pone, o la pone la página',
    });
    expect(FlutterArchitecture.mixin(built), {
      'Mixin · $editor/views/node_menu/node_menu_view_editor.dart · NodeMenuViewEditor',
    });
  });
}
