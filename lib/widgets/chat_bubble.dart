import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatBubble extends StatefulWidget {
  final String message;
  final bool isCurrentUser;
  final DateTime? timestamp;
  final bool showCenteredTimestamp; // For first message or 10min gap

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.timestamp,
    this.showCenteredTimestamp = false,
  });

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool _showTimestamp = false;

  String _formatTimestamp(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    // If message is from today, show only time
    if (difference.inDays == 0) {
      return DateFormat('h:mm a').format(dateTime);
    }
    // If message is from yesterday
    else if (difference.inDays == 1) {
      return 'Yesterday ${DateFormat('h:mm a').format(dateTime)}';
    }
    // If message is older, show date and time
    else {
      return DateFormat('MMM d, h:mm a').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Centered timestamp (for first message or 10-minute gap)
        if (widget.showCenteredTimestamp && widget.timestamp != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _formatTimestamp(widget.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

        // Message bubble with hover/tap timestamp
        MouseRegion(
          onEnter: (_) {
            setState(() {
              _showTimestamp = true;
            });
          },
          onExit: (_) {
            setState(() {
              _showTimestamp = false;
            });
          },
          child: GestureDetector(
            onTap: () {
              setState(() {
                _showTimestamp = !_showTimestamp;
              });
              // Auto-hide after 3 seconds on mobile
              Future.delayed(const Duration(seconds: 3), () {
                if (mounted) {
                  setState(() {
                    _showTimestamp = false;
                  });
                }
              });
            },
            child: Container(
              alignment: widget.isCurrentUser
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: widget.isCurrentUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.7,
                    ),
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: widget.isCurrentUser
                          ? Colors.deepPurple[400]
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.message,
                      style: TextStyle(
                        color: widget.isCurrentUser
                            ? Colors.white
                            : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  // Timestamp below message (shown on hover/tap)
                  if (_showTimestamp && widget.timestamp != null && !widget.showCenteredTimestamp)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 8,
                        right: 8,
                        bottom: 4,
                      ),
                      child: Text(
                        _formatTimestamp(widget.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}