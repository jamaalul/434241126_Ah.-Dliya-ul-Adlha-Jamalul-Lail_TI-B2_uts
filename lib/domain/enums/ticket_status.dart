enum TicketStatus { open, inProgress, resolved, closed }

extension TicketStatusExtension on TicketStatus {
  String get label {
    switch (this) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
    }
  }

  int get stepIndex {
    switch (this) {
      case TicketStatus.open:
        return 0;
      case TicketStatus.inProgress:
        return 1;
      case TicketStatus.resolved:
        return 2;
      case TicketStatus.closed:
        return 3;
    }
  }
}
