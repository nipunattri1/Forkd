enum IssueScope {
  assignedToYou('Assigned to you', 'assigned_to_me'),
  createdByYou('Created by you', 'created_by_me');

  const IssueScope(this.label, this.apiName);
  final String label;
  final String apiName;
}

enum IssueStatus {
  opened('Open'),
  closed('Closed');

  const IssueStatus(this.label);
  final String label;
}

enum IssueSort {
  updated('Last updated'),
  created('Created');

  const IssueSort(this.label);
  final String label;
}
