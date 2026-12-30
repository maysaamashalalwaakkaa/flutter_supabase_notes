import 'package:fielddesk/core/theme/app_theme.dart';
import 'package:fielddesk/featuer/data/repository/note_repository.dart';
import 'package:fielddesk/featuer/presention/manger/note_bloc.dart';
import 'package:fielddesk/featuer/presention/page/auth_home_note_page.dart';
import 'package:fielddesk/featuer/presention/page/home_note_page.dart';
import 'package:fielddesk/services/note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gtuebvxlwlzsxkmaojwn.supabase.co',
    publishableKey: 'sb_publishable_JvavXfjYrlBJNaDuWsRXQw_Ukiy7KTP',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return BlocProvider(
          create: (context) => NoteBloc(
            repository: NoteRepository(
              dataSource: DateNote(),
            ),
          ),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lieghTheme,
            home: Supabase.instance.client.auth.currentUser != null
                ? HomeNotePage()
                : AuthHomeNotePage(),
          ),
        );
      },
    );
  }
}

//tesk_1_2_3_4_5
/*
 home:
      Scaffold(
        body:
        Column(
          children: [
            Center(child:
            Column(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    try{
                      DateNote().delete('Note_ID');
                      // DateNote().update('update', 'hello www');
                      // await DateNote().read();
                    // await DateNote().create('title2', 'content2');
                    // debugPrint('Note added successfully');
                    }
                    catch(e){
                      debugPrint('Error${e}');
                    }

                  },

                    child: Text('action')),
                Text(Supabase.instance.client.auth.currentUser!.email!)
              ],
            )
            ),
                    ],
        ),
      ),
 */
