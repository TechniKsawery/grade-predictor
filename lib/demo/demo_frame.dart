import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../main.dart';
import '../l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Demo frame: an information bar and, on wide screens, a phone-sized view.
class DemoFrame extends StatefulWidget {
  final Widget child;
  final VoidCallback onReset;
  const DemoFrame({super.key, required this.child, required this.onReset});

  @override
  State<DemoFrame> createState() => _DemoFrameState();
}

class _DemoFrameState extends State<DemoFrame> {
  static const double _phoneWidth = 460;
  static final _source = Uri.parse('https://github.com/TechniKsawery/grade-predictor');

  bool _showBar = true;

  Future<void> _reset() async {
    await demoBackend?.reset();
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = math.min(_phoneWidth, media.size.width);
    final framed = media.size.width > _phoneWidth;

    return ColoredBox(
      color: const Color(0xFF01030D),
      child: Column(
        children: [
          if (_showBar) _buildBar(AppLocalizations.of(context)!),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, box) => Container(
                  width: width,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    border: framed
                        ? const Border.symmetric(vertical: BorderSide(color: Color(0x336366F1)))
                        : null,
                  ),
                  child: MediaQuery(
                    data: media.copyWith(size: Size(width, box.maxHeight)),
                    // A separate node, so screen readers can see the demo bar too.
                    child: Semantics(
                      container: true,
                      explicitChildNodes: true,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(AppLocalizations l10n) {
    final style = TextButton.styleFrom(
      foregroundColor: const Color(0xFFA5B4FC),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Material(
      color: const Color(0xFF1E1B4B),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.demoInfo, style: const TextStyle(color: Colors.white, fontSize: 13)),
                TextButton(style: style, onPressed: _reset, child: Text(l10n.demoReset)),
                TextButton(
                  style: style,
                  onPressed: () => launchUrl(_source),
                  child: Text(l10n.demoSource),
                ),
                TextButton(
                  style: style,
                  onPressed: () => setState(() => _showBar = false),
                  child: Text(l10n.demoHide),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
