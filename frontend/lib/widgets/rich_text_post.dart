import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// Widget to display text with clickable hashtags and mentions
class RichTextPost extends StatelessWidget {
  final String text;
  final TextStyle? defaultStyle;
  final TextStyle? hashtagStyle;
  final TextStyle? mentionStyle;
  final Function(String)? onHashtagTap;
  final Function(String)? onMentionTap;

  const RichTextPost({
    Key? key,
    required this.text,
    this.defaultStyle,
    this.hashtagStyle,
    this.mentionStyle,
    this.onHashtagTap,
    this.onMentionTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultTextStyle =
        defaultStyle ?? theme.textTheme.bodyMedium ?? const TextStyle();
    final hashtagTextStyle =
        hashtagStyle ??
        defaultTextStyle.copyWith(
          color: Colors.blue,
          fontWeight: FontWeight.w600,
        );
    final mentionTextStyle =
        mentionStyle ??
        defaultTextStyle.copyWith(
          color: Colors.blue,
          fontWeight: FontWeight.w600,
        );

    // Parse text and create TextSpans
    final List<TextSpan> spans = _parseText(
      text,
      defaultTextStyle,
      hashtagTextStyle,
      mentionTextStyle,
    );

    return RichText(text: TextSpan(children: spans));
  }

  List<TextSpan> _parseText(
    String text,
    TextStyle defaultStyle,
    TextStyle hashtagStyle,
    TextStyle mentionStyle,
  ) {
    final List<TextSpan> spans = [];

    // Combined pattern to find all hashtags and mentions
    final combinedPattern = RegExp(
      r'(#[A-Za-z_][A-Za-z0-9_]*|@[A-Za-z_][A-Za-z0-9_]*)',
    );

    int lastMatchEnd = 0;

    for (final match in combinedPattern.allMatches(text)) {
      // Add text before match
      if (match.start > lastMatchEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastMatchEnd, match.start),
            style: defaultStyle,
          ),
        );
      }

      final matchedText = match.group(0)!;

      if (matchedText.startsWith('#')) {
        // Hashtag
        final tag = matchedText.substring(1); // Remove #
        spans.add(
          TextSpan(
            text: matchedText,
            style: hashtagStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                onHashtagTap?.call(tag);
              },
          ),
        );
      } else if (matchedText.startsWith('@')) {
        // Mention
        final username = matchedText.substring(1); // Remove @
        spans.add(
          TextSpan(
            text: matchedText,
            style: mentionStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                onMentionTap?.call(username);
              },
          ),
        );
      }

      lastMatchEnd = match.end;
    }

    // Add remaining text
    if (lastMatchEnd < text.length) {
      spans.add(
        TextSpan(text: text.substring(lastMatchEnd), style: defaultStyle),
      );
    }

    return spans;
  }
}
