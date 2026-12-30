import 'package:fielddesk/core/theme/app_colors.dart';
import 'package:fielddesk/featuer/data/model/note_model.dart';
import 'package:fielddesk/featuer/presention/manger/note_bloc.dart';
import 'package:fielddesk/services/auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'add_note.dart';
import 'auth_home_note_page.dart';

class HomeNotePage extends StatefulWidget {
  const HomeNotePage({super.key});

  @override
  State<HomeNotePage> createState() => _HomeNotePageState();
}

class _HomeNotePageState extends State<HomeNotePage> {
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadNote();
  }

  void loadNote() {
    context.read<NoteBloc>().add(GetAllNotesEvent());
  }

  Future<void> refreshNotes() async {
    final bloc = context.read<NoteBloc>();

    final result = bloc.stream.firstWhere(
          (state) =>
      state is GetAllNotesSuccess ||
          state is NoteError,
    );

    bloc.add(GetAllNotesEvent());

    await result;
  }

  Future<void> logout() async {
    try {
      await AuthSupa().logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => AuthHomeNotePage(),
        ),
            (route) => false,
      );
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> deleteNote(NoteModel note) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Note'),
          content: Text(
            'Are you sure you want to delete this note?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      context.read<NoteBloc>().add(
        DeleteNoteEvent(
          id: note.id,
          imagePath: note.imagePath,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: Icon(Icons.logout),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(Icons.add),
        label: Text('New Note'),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddNote(),
            ),
          );

          if (!mounted) return;

          if (result == true) {
            loadNote();
          }
        },
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.r),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Notes',
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 16.h),

              // Search
              TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search notes...',
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Color(0xff353438),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 20.h),

              Expanded(
                child: BlocConsumer<NoteBloc, NoteState>(
                  listener: (context, state) {
                    if (state is DeleteNoteSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Note deleted successfully',
                          ),
                        ),
                      );
                    }
                  },

                  builder: (context, state) {

                    // Loading
                    if (state is NoteLoading ||
                        state is NoteInitial) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    // Error
                    if (state is NoteError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Text(
                              'Failed to load notes',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16.sp,
                              ),
                            ),

                            SizedBox(height: 12.h),

                            ElevatedButton(
                              onPressed: loadNote,
                              child: Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    }

                    // Success
                    if (state is GetAllNotesSuccess) {
                      final query =
                      searchQuery.trim().toLowerCase();

                      final filteredNotes =
                      state.notes.where((note) {
                        return note.title
                            .toLowerCase()
                            .contains(query) ||
                            note.content
                                .toLowerCase()
                                .contains(query);
                      }).toList();

                      return Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${filteredNotes.length} Notes',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14.sp,
                            ),
                          ),

                          SizedBox(height: 12.h),

                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: refreshNotes,

                              child: filteredNotes.isEmpty
                                  ? ListView(
                                physics:
                                AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(height: 100.h),
                                  Center(
                                    child: Text(
                                      'No notes found',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                                  : ListView.builder(
                                physics:
                                AlwaysScrollableScrollPhysics(),
                                itemCount:
                                filteredNotes.length,

                                itemBuilder:
                                    (context, index) {
                                  final notes =
                                  filteredNotes[index];

                                  final imagePath =
                                      notes.imagePath ?? '';

                                  final date =
                                  (notes.updatedAt ??
                                      notes.createdAt)
                                      .toLocal();

                                  return Container(
                                    margin: EdgeInsets.only(
                                      bottom: 14.h,
                                    ),
                                    padding:
                                    EdgeInsets.all(14.r),

                                    decoration: BoxDecoration(
                                      color: Color(0xff353438),
                                      borderRadius:
                                      BorderRadius.circular(
                                        16.r,
                                      ),
                                    ),

                                    child: Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        // Image
                                        ClipRRect(
                                          borderRadius:
                                          BorderRadius.circular(
                                            12.r,
                                          ),
                                          child: SizedBox(
                                            width: 75.w,
                                            height: 85.h,

                                            child: imagePath
                                                .isNotEmpty
                                                ? FutureBuilder<String>(
                                              future: context
                                                  .read<NoteBloc>()
                                                  .repository
                                                  .getImageUrl(
                                                imagePath,
                                              ),

                                              builder:
                                                  (context,
                                                  snapshot) {
                                                if (snapshot
                                                    .connectionState ==
                                                    ConnectionState
                                                        .waiting) {
                                                  return Center(
                                                    child:
                                                    CircularProgressIndicator(),
                                                  );
                                                }

                                                if (snapshot
                                                    .hasError ||
                                                    !snapshot
                                                        .hasData) {
                                                  return Icon(
                                                    Icons
                                                        .broken_image_outlined,
                                                    color:
                                                    Colors.grey,
                                                  );
                                                }

                                                return Image.network(
                                                  snapshot.data!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (context,
                                                      error,
                                                      stackTrace) {
                                                    return Icon(
                                                      Icons
                                                          .broken_image_outlined,
                                                    );
                                                  },
                                                );
                                              },
                                            )
                                                : Container(
                                              color:
                                              Color(0xff454449),
                                              child: Icon(
                                                Icons
                                                    .description_outlined,
                                                color:
                                                AppColors.primary,
                                                size: 32.r,
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: 12.w),

                                        // Note information
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                notes.title,
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color:
                                                  AppColors.textColor,
                                                  fontSize: 17.sp,
                                                  fontWeight:
                                                  FontWeight.bold,
                                                ),
                                              ),

                                              SizedBox(height: 8.h),

                                              Text(
                                                notes.content,
                                                maxLines: 2,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 14.sp,
                                                ),
                                              ),

                                              SizedBox(height: 8.h),

                                              Text(
                                                MaterialLocalizations.of(
                                                  context,
                                                ).formatFullDate(date),
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Edit and Delete
                                        Column(
                                          children: [
                                            IconButton(
                                              tooltip: 'Edit',
                                              icon: Icon(
                                                Icons.edit_outlined,
                                                color:
                                                AppColors.primary,
                                              ),

                                              onPressed: () async {
                                                final result =
                                                await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        AddNote(
                                                          note: notes,
                                                        ),
                                                  ),
                                                );

                                                if (!mounted) return;

                                                if (result == true) {
                                                  loadNote();
                                                }
                                              },
                                            ),

                                            IconButton(
                                              tooltip: 'Delete',
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                              onPressed: () {
                                                deleteNote(notes);
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}