import 'dart:typed_data';

import 'package:fielddesk/core/theme/app_colors.dart';
import 'package:fielddesk/featuer/data/model/note_model.dart';
import 'package:fielddesk/featuer/presention/manger/note_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class AddNote extends StatefulWidget {
  final NoteModel? note;

  const AddNote({super.key, this.note});

  @override
  State<AddNote> createState() => _AddNoteState();
}

class _AddNoteState extends State<AddNote> {
  final titelController = TextEditingController();
  final contentlController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  Uint8List? pickedImge;
  String oldImagePath = '';
  String? imageExt;

  Future<String>? oldImageUrl;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.note != null) {
      titelController.text = widget.note!.title;
      contentlController.text = widget.note!.content;
      oldImagePath = widget.note!.imagePath ?? '';

      if (oldImagePath.isNotEmpty) {
        oldImageUrl = context
            .read<NoteBloc>()
            .repository
            .getImageUrl(oldImagePath);
      }
    }
  }

  @override
  void dispose() {
    titelController.dispose();
    contentlController.dispose();
    super.dispose();
  }

  // Pick Image
  Future<void> pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        pickedImge = bytes;
        imageExt = image.name.split('.').last;
      });
    }
  }

  // Save Note
  void saveNote() {
    final bloc = context.read<NoteBloc>();

    if (isSaving || bloc.state is NoteLoading) {
      return;
    }

    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    if (widget.note == null) {
      bloc.add(
        AddNoteEvent(
          title: titelController.text.trim(),
          content: contentlController.text.trim(),
          image: pickedImge,
          imageExt: imageExt,
        ),
      );
    } else {
      bloc.add(
        UpdateNoteEvent(
          id: widget.note!.id,
          title: titelController.text.trim(),
          content: contentlController.text.trim(),
          oldImagePath: oldImagePath,
          image: pickedImge,
          imageExt: imageExt,
        ),
      );
    }
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Color(0xff353438),
      contentPadding: EdgeInsets.all(16.r),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(
          color: Color(0xff454449),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(
          color: AppColors.primary,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: Colors.red),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.note != null;

    final hasImage =
        pickedImge != null || oldImagePath.isNotEmpty;

    return BlocConsumer<NoteBloc, NoteState>(
      listener: (context, state) {
        if (!isSaving) return;

        if ((!isEdit && state is AddNoteSuccess) ||
            (isEdit && state is UpdateNoteSuccess)) {
          Navigator.pop(context, true);
        }

        if (state is NoteError) {
          setState(() {
            isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save note'),
              backgroundColor: Colors.red.shade700,
            ),
          );

          debugPrint(state.message);
        }
      },

      builder: (context, state) {
        final isLoading = isSaving || state is NoteLoading;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isEdit ? 'Edit Note' : 'New Note',
            ),
          ),

          body: SafeArea(
            child: Form(
              key: formKey,

              child: ListView(
                padding: EdgeInsets.all(20.r),

                children: [
                  Text(
                    isEdit
                        ? 'Update your note'
                        : 'Create a note',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8.h),

                  Text(
                    isEdit
                        ? 'Keep your thoughts up to date.'
                        : 'Capture your ideas and thoughts.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14.sp,
                    ),
                  ),

                  SizedBox(height: 28.h),

                  // Title
                  Text(
                    'Title',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 10.h),

                  TextFormField(
                    controller: titelController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.text,
                    textCapitalization:
                    TextCapitalization.sentences,

                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 15.sp,
                    ),

                    decoration: inputDecoration(
                      'Enter note title',
                    ),

                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Please enter a title';
                      }

                      return null;
                    },
                  ),

                  SizedBox(height: 22.h),

                  // Content
                  Text(
                    'Content',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 10.h),

                  TextFormField(
                    controller: contentlController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.multiline,
                    textCapitalization:
                    TextCapitalization.sentences,
                    maxLines: 6,

                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 15.sp,
                    ),

                    decoration: inputDecoration(
                      'Write your thoughts here...',
                    ),

                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Please enter your content';
                      }

                      return null;
                    },
                  ),

                  SizedBox(height: 24.h),

                  // Attachment
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [
                      Text(
                        'Attachment',
                        style: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        'Optional',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  GestureDetector(
                    onTap: isLoading ? null : pickImage,

                    child: Container(
                      height: hasImage ? 200.h : 150.h,
                      width: double.infinity,

                      decoration: BoxDecoration(
                        color: Color(0xff353438),
                        borderRadius:
                        BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Color(0xff454449),
                        ),
                      ),

                      child: ClipRRect(
                        borderRadius:
                        BorderRadius.circular(16.r),

                        child: pickedImge != null
                            ? Image.memory(
                          pickedImge!,
                          fit: BoxFit.cover,
                        )
                            : oldImagePath.isNotEmpty
                            ? FutureBuilder<String>(
                          future: oldImageUrl,

                          builder:
                              (context, snapshot) {
                            if (snapshot
                                .connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child:
                                CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              );
                            }

                            if (snapshot.hasError ||
                                !snapshot.hasData) {
                              return Icon(
                                Icons.broken_image_outlined,
                                color: Colors.red,
                                size: 40.sp,
                              );
                            }

                            return Image.network(
                              snapshot.data!,
                              fit: BoxFit.cover,

                              errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                  ) {
                                return Icon(
                                  Icons.broken_image_outlined,
                                  color: Colors.red,
                                  size: 40.sp,
                                );
                              },
                            );
                          },
                        )
                            : Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,

                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.primary,
                              size: 42.sp,
                            ),

                            SizedBox(height: 10.h),

                            Text(
                              'Add an image',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            SizedBox(height: 6.h),

                            Text(
                              'Choose from your gallery',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (hasImage)
                    TextButton.icon(
                      onPressed: isLoading ? null : pickImage,

                      icon: Icon(
                        Icons.image_outlined,
                        color: AppColors.primary,
                      ),

                      label: Text(
                        'Change Image',
                        style: TextStyle(
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                  SizedBox(height: 28.h),

                  // Save Button
                  SizedBox(
                    height: 52.h,

                    child: ElevatedButton(
                      onPressed: isLoading ? null : saveNote,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14.r),
                        ),
                      ),

                      child: isLoading
                          ? SizedBox(
                        width: 22.w,
                        height: 22.w,

                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      )
                          : Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [
                          Icon(Icons.check),

                          SizedBox(width: 8.w),

                          Text(
                            isEdit
                                ? 'Update Note'
                                : 'Save Note',

                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}