import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'flutter_architecture.dart';
import 'scan_architecture.dart';

/// **The rules that Kitsune for screens and Flutter add** to those of the Base,
/// which its tool checks (`kitsune_architecture_test.dart`). The last six start
/// without a list of exceptions.
void main() {
  final files = ScanArchitecture.files();

  test('Owner · the owner goes in the name, at the end', () {
    expectRuleArchitecture('Owner', FlutterArchitecture.owner(files));
  });

  test('Family · a class of a Flutter family ends like it', () {
    expectNoFaultsArchitecture('Family', FlutterArchitecture.family(files));
  });

  test('Foreign · a piece of a screen is only used by its screen', () {
    expectRuleArchitecture('Foreign', FlutterArchitecture.foreign(files));
  });

  test('Door · a layout only exports its pages, and a page, nothing', () {
    expectRuleArchitecture('Door', FlutterArchitecture.door(files));
  });

  test('Level · what returns a widget in a view carries its level', () {
    expectRuleArchitecture('Level', FlutterArchitecture.level(files));
  });

  test('Piece · a private piece of a view says its level', () {
    expectRuleArchitecture('Piece', FlutterArchitecture.piece(files));
  });

  test('Component · the pieces of a component carry no level', () {
    expectRuleArchitecture(
      'Component',
      FlutterArchitecture.componentLevel(files),
    );
  });

  test('Main · a name with the type of a piece is the one of the file', () {
    expectRuleArchitecture('Main', FlutterArchitecture.principal(files));
  });

  test('Part · a part does not read the logic', () {
    expectRuleArchitecture('Part', FlutterArchitecture.part(files));
  });

  test('Independent · a component receives everything through parameters', () {
    expectNoFaultsArchitecture(
      'Independent',
      FlutterArchitecture.independent(files),
    );
  });

  test('Helper · a helper knows types, it does not read state', () {
    expectNoFaultsArchitecture('Helper', FlutterArchitecture.helper(files));
  });

  test('Logic · a logic does not know the pieces', () {
    expectNoFaultsArchitecture('Logic', FlutterArchitecture.logic(files));
  });

  test('Side · no sub-view places another, nor the view a part', () {
    expectNoFaultsArchitecture('Side', FlutterArchitecture.sideways(files));
  });

  test('Private · a piece only its file uses is private', () {
    expectNoFaultsArchitecture('Private', FlutterArchitecture.hidden(files));
  });

  test('Static · a piece has no public statics, except its entry', () {
    expectNoFaultsArchitecture(
      'Static',
      FlutterArchitecture.staticMember(files),
    );
  });

  test('Loose · what is loose and public in a view is a piece or an entry', () {
    expectNoFaultsArchitecture('Loose', FlutterArchitecture.loose(files));
  });

  test(
    'View · a view only another one builds is its scope, or the page places it',
    () {
      expectNoFaultsArchitecture('View', FlutterArchitecture.builtByOne(files));
    },
  );

  test('Mixin · nothing is mixed into the views', () {
    expectNoFaultsArchitecture('Mixin', FlutterArchitecture.mixin(files));
  });

  test('The rules see what they have to see', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);

    // A name without its owner.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart',
          'class TaskListView {}',
        ),
      ]),
      contains(
        'Owner · lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart · TaskListView',
      ),
    );
    // A public function only carries the order if it returns a piece.
    expect(
      FlutterArchitecture.owner([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'Widget badge(String text) => Text(text);\n'
              'String shortDate(DateTime date) => '
              ';',
        ),
      ]),
      {'Owner · lib/interface/shared/helpers/x/x_helper_shared.dart · badge'},
    );
    // A view of another screen.
    expect(
      FlutterArchitecture.foreign([
        file(
          'lib/interface/layouts/home/pages/projects/projects_page_home.dart',
          "import '${ScanArchitecture.package}interface/pages/project_detail/views/views_project_detail.dart';",
        ),
      ]),
      hasLength(1),
    );
    // The barrel above, which lets them out to everyone.
    expect(
      FlutterArchitecture.foreign([
        file(
          'lib/interface/pages/pages_interface.dart',
          "export 'project_detail/project_detail_page.dart';\n"
              "export 'project_detail/views/views_project_detail.dart';",
        ),
      ]),
      {
        'Foreign · lib/interface/pages/pages_interface.dart · lib/interface/pages/project_detail/views/views_project_detail.dart',
      },
    );
    // A page that exports its views, and a layout that exports its own: only
    // its pages leave a layout.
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
        'Door · lib/interface/pages/project_detail/project_detail_page.dart · lib/interface/pages/project_detail/views/views_project_detail.dart',
        'Door · lib/interface/layouts/home/home_layout.dart · lib/interface/layouts/home/views/views_home.dart',
        'Door · lib/interface/layouts/home/pages/projects/projects_page_home.dart · lib/interface/layouts/home/pages/projects/views/views_projects_home.dart',
      },
    );
    // A method of a view without a level.
    expect(
      FlutterArchitecture.level([
        file(
          'lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart',
          '  Widget _list() => const SizedBox();',
        ),
      ]),
      hasLength(1),
    );
    // The state of a view is not a piece; a private widget without a level is.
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
        'Piece · lib/interface/pages/project_detail/views/task_list/task_list_view_project_detail.dart · _HeaderView',
      },
    );
    // A piece of a component with a level name; `Viewport` is not one.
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
        'Component · lib/interface/shared/components/cover/cover_component_shared.dart · _LazyImageView',
        'Component · lib/interface/shared/components/cover/cover_component_shared.dart · _captionSubView',
      },
    );
    // A state with the type of its logic, and two logics in one file.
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
        'Main · lib/interface/shared/logic/files/files_logic_shared.dart · StateFilesLogicShared',
        'Main · lib/interface/pages/editor/logic/catalog/catalog_logic_editor.dart · LabelsCatalogLogicEditor',
        'Main · lib/interface/pages/editor/logic/catalog/catalog_logic_editor.dart · CategoriesCatalogLogicEditor',
      },
    );
    // A domain named like a type: the word is the concept…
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
    // …but a screen's own file, which does not repeat its owner, still has a
    // single main one.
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
        'Main · lib/interface/pages/editor/editor_page.dart · OtherPage',
        'Main · lib/interface/pages/editor/logic/editor/editor_logic.dart · StateEditorLogic',
        'Main · lib/interface/layouts/home/pages/detail/detail_page_home.dart · OtherDetailPageHome',
      },
    );
    // The folder of a helper, and a mixin without its owner.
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
        'Owner · lib/interface/pages/editor/helpers/link/container/address_reason_helper_editor.dart',
        'Owner · lib/interface/pages/editor/logic/rail/container/jump_rail_logic_editor.dart · JumpRailLogic',
      },
    );
    // A part that reads the logic.
    expect(
      FlutterArchitecture.part([
        file(
          'lib/interface/x.dart',
          'class _RowPartViewList extends ConsumerWidget {}',
        ),
      ]),
      hasLength(1),
    );
    // A file of a component that does not carry the name of its folder.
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
        'Owner · lib/interface/pages/editor/components/notes/container/note_row_component_editor.dart',
      },
    );
    // In a Flutter family, the owner goes before the suffix.
    final intents = [
      file(
        'lib/interface/pages/editor/editor_page.dart',
        'class SaveSummaryEditorIntent extends Intent {}\n'
            'class SaveSummaryIntentEditor extends Intent {}\n'
            'class _RulerPainter extends CustomPainter {}',
      ),
    ];
    expect(FlutterArchitecture.family(intents), {
      'Family · lib/interface/pages/editor/editor_page.dart · SaveSummaryIntentEditor · Intent',
    });
    expect(
      FlutterArchitecture.owner(intents),
      isNot(
        contains(
          'Owner · lib/interface/pages/editor/editor_page.dart · SaveSummaryEditorIntent',
        ),
      ),
    );
    // A component that imports the texts of the project.
    expect(
      FlutterArchitecture.independent([
        file(
          'lib/interface/shared/components/x/x_component_shared.dart',
          "import '${ScanArchitecture.package}interface/shared/texts/texts_shared.dart';",
        ),
      ]),
      hasLength(1),
    );
    // A component that comes in through the barrel of `shared/`: it uses
    // another component, and that it may; a helper, an injection and a text,
    // no. A field of its own named like a text is its own, and a word in a
    // string is not a name.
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
        'Independent · lib/interface/pages/editor/components/x/x_component_editor.dart:7 · helpers · shortDate',
        'Independent · lib/interface/pages/editor/components/x/x_component_editor.dart:8 · injections · xInjectionProvider',
        'Independent · lib/interface/pages/editor/components/x/x_component_editor.dart:9 · texts · titleTextShared',
      },
    );
    // What it does not do it does not do through another either: neither an
    // `of(context)` of the project, nor an extension that navigates or uses the
    // core. Flutter's theme, an extension that uses none of that and what its
    // own component gives, yes.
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
        'Independent · lib/interface/shared/components/x/x_component_shared.dart:4 · FrameComponentShared.of',
        'Independent · lib/interface/shared/components/x/x_component_shared.dart:5 · go_router · openAbout',
        'Independent · lib/interface/shared/components/x/x_component_shared.dart:6 · core · showFailure',
      },
    );
    // **And the chain is followed to the end**: an `of` that calls another, or
    // that is in another file of its component; one that looks up a widget,
    // that gives a function or that uses an extension; a loose function; a
    // constructor that receives the `context`, or a class that keeps it; what
    // is inherited; and an extension, of any type a component can have, that
    // calls an `of`, that looks it up itself or that uses another.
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
      // Nor if the `context` has another name, nor if it looks it up itself.
      (
        'Builder(builder: (inner) => FrameComponentShared.of(inner))',
        'FrameComponentShared.of',
      ),
      (
        'context.dependOnInheritedWidgetOfExactType<FrameComponentShared>()',
        'FrameComponentShared',
      ),
      // Without the type it is not known what it looks up: it has to be said.
      (
        'context.dependOnInheritedWidgetOfExactType()',
        'lookup without its type',
      ),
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
    // An `of` that only gives the theme, looking up a Flutter widget, using a
    // component that reads its own and a name that an extension of a type of
    // the core also has, yes.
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
    // A component that imports the core and reads a provider.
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
    // Of a string, what it interpolates is seen, even if it has another inside,
    // and nothing else: neither its text, nor a comment, nor an `r'…'` string.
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
    // A helper that reads state.
    expect(
      FlutterArchitecture.helper([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'String of(WidgetRef ref) => ref.read(tasksInjectionProvider);',
        ),
      ]),
      hasLength(2),
    );
    // A helper does not receive a consumer: it receives a function that gives
    // the decision, and the consumer is read by the logic that calls it (case
    // F19).
    expect(
      FlutterArchitecture.helper([
        file(
          'lib/interface/shared/helpers/x/x_helper_shared.dart',
          'List<int> fit(TasksConsumerRule tasks) => [];\n'
              'List<int> fill(KeepsTasksDataRule Function(int) keepsOf) => [];',
        ),
      ]),
      {
        'Helper · lib/interface/shared/helpers/x/x_helper_shared.dart:1 · TasksConsumerRule',
      },
    );

    // Nothing goes sideways: the scope of the shape places the text and its
    // marks; in the file of the view, a sub-view places a scope, and the view,
    // a part. The view does place its scopes, and each scope, its own. Of what
    // is static, only what is public in a piece and does not build it counts.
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
      'Side · $shape · TextSubViewFormatEditor',
      'Side · $shape · MarksSubViewTextFormatEditor',
      'Side · $view · _r · rowPartViewTextFormatEditor',
      'Side · $view · _bodySubViewFormatEditor · ShapeSubViewFormatEditor',
      // A method of the view with a level is a piece of it, even inside the
      // class; `build` and another method without a level belong to the view,
      // and so do a data class or a record.
      'Side · $view · _barPartViewFormatEditor · ShapeSubViewFormatEditor',
    });
    expect(FlutterArchitecture.hidden(views), {
      'Private · $text · RulerSubViewTextFormatEditor',
    });
    expect(FlutterArchitecture.staticMember(views), {
      'Static · $text · MarksSubViewTextFormatEditor.gap',
      'Static · $text · MarksSubViewTextFormatEditor.inner',
      'Static · $text · MarksSubViewTextFormatEditor.later',
    });

    // What is loose in a view: the table works out where the cursor falls, puts
    // its pieces in the list of another, paints on a `Canvas` and keeps a
    // constant; none of that is a piece. The layer returns a record with
    // pieces, and the view places it; the dialog opens its piece; what paints
    // and what is private do not count.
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
      'Loose · $table · spotTableManuscriptEditor',
      'Loose · $table · freeTableManuscriptEditor',
      'Loose · $table · paintTableManuscriptEditor',
      'Loose · $table · gapTableManuscriptEditor',
      'Loose · $table · widthSubViewManuscriptEditor',
      'Loose · $table · rowsTableManuscriptEditor',
    });
    // The layer counts in *Nothing goes sideways* by what it returns: the table
    // does not place it.
    expect(
      FlutterArchitecture.sideways([
        ...loose,
        file(
          '$manuscript/table/container/cell_part_view_table_manuscript_editor.dart',
          'Widget _b() => layerManuscriptEditor(1).front;',
        ),
      ]),
      {
        'Side · $manuscript/table/container/cell_part_view_table_manuscript_editor.dart · layerManuscriptEditor',
      },
    );

    // A scope is recognized by its place, not by its name (case F20): those of
    // the `container/` are called `…_view_…`, and they are scopes. The view
    // places them, and none places another.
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
        'Side · $plans/container/price_plans_view_home.dart · CloudPlansViewHome',
      },
    );
    // The view does not share a `container/` with its scope: behind a normal
    // barrel both are views, and one is only built by the other.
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
        'View · $plans/container/section_plans_view_home.dart · CloudPlansViewHome · sub-view of who places it, or the page places it',
      },
    );

    // The type the view gives is used by all its sub-views (case F14). If the
    // view does not use it, two scopes share something without the view placing
    // it; and if there is a piece in its scope, it belongs to that scope.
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
        'Side · $format/table/table_format_editor.dart · ArgsFormatEditor';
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

    // A view that only another view builds: the header is only placed by the
    // explorer. The navigator is placed by the page, and the explorer only uses
    // a static of it; the card is placed by the page and the explorer, the
    // latter through a named constructor. And the menu, a `mixin` of the state,
    // is not a place.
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
      'View · $explorer · HeaderViewEditor · sub-view of who places it, or the page places it',
    });
    expect(FlutterArchitecture.mixin(built), {
      'Mixin · $editor/views/node_menu/node_menu_view_editor.dart · NodeMenuViewEditor',
    });
  });
}
