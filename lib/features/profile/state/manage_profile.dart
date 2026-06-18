class ManageProfileState {
  final bool isLoading;
  final String? error;

  const ManageProfileState({this.isLoading = false, this.error});

  ManageProfileState copyWith({bool? isLoading, String? error}) {
    return ManageProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
