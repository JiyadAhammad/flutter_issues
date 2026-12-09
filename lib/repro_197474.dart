import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: Repro()));

/// One TextField that shows one of two drafts at a time. Each draft has its
/// own TextEditingController; "Switch draft" swaps the field's controller.
class Repro extends StatefulWidget {
  const Repro({super.key});

  @override
  State<Repro> createState() => _ReproState();
}

class _ReproState extends State<Repro> {
  final List<TextEditingController> _drafts = <TextEditingController>[
    for (final String text in <String>['apple', 'banana'])
      TextEditingController.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      ),
  ];
  final UndoHistoryController _undoController = UndoHistoryController();
  int _shown = 0;

  @override
  void dispose() {
    for (final TextEditingController draft in _drafts) {
      draft.dispose();
    }
    _undoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        // The buttons are in the field's tap region, so clicking them keeps
        // the field focused.
        child: TextFieldTapRegion(
          child: Column(
            children: <Widget>[
              TextField(
                autofocus: true,
                controller: _drafts[_shown],
                undoController: _undoController,
                // Workaround: give each controller a field of its own.
                // key: ObjectKey(_drafts[_shown]),
              ),
              Row(
                children: <Widget>[
                  TextButton(
                    onPressed: () => setState(() => _shown = 1 - _shown),
                    child: const Text('Switch draft'),
                  ),
                  ValueListenableBuilder<UndoHistoryValue>(
                    valueListenable: _undoController,
                    builder: (BuildContext context, UndoHistoryValue value, _) {
                      return Row(
                        children: <Widget>[
                          TextButton(
                            onPressed: value.canUndo ? _undoController.undo : null,
                            child: const Text('Undo'),
                          ),
                          TextButton(
                            onPressed: value.canRedo ? _undoController.redo : null,
                            child: const Text('Redo'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
