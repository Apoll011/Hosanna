/// Shell branch indices for the [StatefulShellRoute.indexedStack] declared in
/// router.dart.
///
/// A branch's index equals its position in the `branches` list. Shell
/// destinations point at these branches rather than relying on order; the
/// sidebar/drawer rows and the Floating Nav Bar can present them in any order.
const int kSongsBranch = 0;
const int kServicesBranch = 1;
const int kMetronomeBranch = 2;
const int kCircleOfFifthsBranch = 3;
const int kFoldersBranch = 4;
const int kCollectionsBranch = 5;
const int kSettingsBranch = 6;
const int kAgendaBranch = 7;
const int kTunerBranch = 8;

/// Landing branch for the current role: musicians open the song library,
/// everyone else opens the service list.
int homeBranchFor({required bool musicianMode}) =>
    musicianMode ? kSongsBranch : kServicesBranch;

/// Route path matching [homeBranchFor].
String homePathFor({required bool musicianMode}) =>
    musicianMode ? '/songs' : '/services';
