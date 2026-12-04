import '../../../core/utils/json_read.dart';

class TrackingTicket {
  const TrackingTicket({
    required this.ticket,
    required this.expiresIn,
    required this.url,
  });

  final String ticket;
  final int expiresIn;
  final String url;

  factory TrackingTicket.fromJson(Map<String, dynamic> json) {
    return TrackingTicket(
      ticket: readString(json['ticket']),
      expiresIn: readInt(json['expires_in']),
      url: readString(json['url']),
    );
  }
}