enum MrScope {
  assignedToYou('Assigned to you'),
  reviewRequested('Review requested'),
  createdByYou('Created by you');

  const MrScope(this.label);
  final String label;
}

enum MrStatus {
  opened('Open'),
  merged('Merged'),
  closed('Closed'),
  all('All');

  const MrStatus(this.label);
  final String label;
}

enum MrSort {
  updated('Last updated'),
  created('Created');

  const MrSort(this.label);
  final String label;
}
