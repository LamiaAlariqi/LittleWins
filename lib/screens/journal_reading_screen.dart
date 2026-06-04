import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamialog/models/reading_model.dart';
import 'dart:async';
import '../cubits/reading_cubit/reading_cubit.dart';
import '../cubits/reading_cubit/reading_state.dart';
import '../cubits/journal_cubit/journal_cubit.dart';
import '../cubits/journal_cubit/journal_state.dart';
import '../cubits/quran_cubit/quran_cubit.dart';
import '../cubits/quran_cubit/quran_state.dart';
import '../theme/app_theme.dart';

class JournalReadingScreen extends StatelessWidget {
  const JournalReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('السجل الروحي والمعرفي'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'القرآن', icon: Icon(Icons.auto_stories)),
              Tab(text: 'يومياتي', icon: Icon(Icons.book)),
              Tab(text: 'القراءة', icon: Icon(Icons.menu_book)),
            ],
          ),
        ),
        body: TabBarView(
          children: [_QuranView(), _JournalView(), _ReadingView()],
        ),
      ),
    );
  }
}

class _JournalView extends StatefulWidget {
  const _JournalView();

  @override
  State<_JournalView> createState() => _JournalViewState();
}

class _JournalViewState extends State<_JournalView> {
  final _contentController = TextEditingController();
  int _mood = 2; // Default to normal
  String? _currentJournalId;
  bool _isInit = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _contentController.dispose();
    super.dispose();
  }

  void _saveData() {
    context.read<JournalCubit>().saveJournal(
      id: _currentJournalId,
      content: _contentController.text,
      moodRating: _mood,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JournalCubit, JournalState>(
      listener: (context, state) {
        if (state is JournalLoaded && !_isInit) {
          final now = DateTime.now();
          final todaysJournal = state.journals
              .where(
                (j) =>
                    j.date.year == now.year &&
                    j.date.day == now.day &&
                    j.date.month == now.month,
              )
              .firstOrNull;

          if (todaysJournal != null) {
            _contentController.text = todaysJournal.content;
            _mood = todaysJournal.moodRating;
            _currentJournalId = todaysJournal.id;
          }
          _isInit = true;
        }
      },
      builder: (context, state) {
        if (state is JournalLoaded) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'كيف كان يومك؟',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildMoodSelector(),
                SizedBox(height: 24.h),
                TextField(
                  controller: _contentController,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText: 'اكتب هنا ما يخطر ببالك...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(seconds: 2), () {
                      _saveData();
                    });
                  },
                ),
                SizedBox(height: 24.h),
                ElevatedButton.icon(
                  onPressed: () {
                    _saveData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم بحمد الله حفظ اليوميات بنجاح!'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(Icons.save),
                  label: Text('حفظ اليوميات'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
                SizedBox(height: 12.h),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'يتم الحفظ التلقائي أيضاً أثناء الكتابة',
                    style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                  ),
                ),
                SizedBox(height: 32.h),
                const Divider(),
                SizedBox(height: 16.h),
                Text(
                  'سجل الأيام السابقة 📖',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                Builder(
                  builder: (context) {
                    final sortedJournals = state.journals.toList()
                      ..sort((a, b) => b.date.compareTo(a.date));
                    if (sortedJournals.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0.w),
                          child: Text('لم يُسجل أي يوميات بعد!'),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sortedJournals.length,
                      itemBuilder: (context, index) {
                        final journal = sortedJournals[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 12.h),
                          child: Padding(
                            padding: EdgeInsets.all(16.0.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${journal.date.day}/${journal.date.month}/${journal.date.year}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueAccent,
                                      ),
                                    ),
                                    Text(_getMoodEmoji(journal.moodRating)),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  journal.content,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        }
        return Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildMoodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [1, 2, 3].map((rating) {
        return InkWell(
          onTap: () {
            setState(() => _mood = rating);
            _saveData();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: _mood == rating
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              _getMoodEmoji(rating),
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _getMoodEmoji(int rating) {
    switch (rating) {
      case 1:
        return '😞 متعب';
      case 2:
        return '😐 عادي';
      case 3:
        return '😄 سعيد';
      default:
        return '😐 عادي';
    }
  }
}

class _ReadingView extends StatelessWidget {
  const _ReadingView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReadingCubit, ReadingState>(
      builder: (context, state) {
        if (state is ReadingLoaded) {
          return Padding(
            padding: EdgeInsets.all(16.0.w),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showLogReadingDialog(context),
                  icon: Icon(Icons.add),
                  label: Text('تسجيل قراءة جديدة'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                SizedBox(height: 24.h),
                Expanded(
                  child: state.readings.isEmpty
                      ? Center(child: Text('لا يوجد سجل قراءة بعد'))
                      : Builder(
                          builder: (context) {
                            // Group readings by book title
                            final Map<String, Map<String, dynamic>> books = {};
                            for (var reading in state.readings) {
                              final title = reading.bookTitle.trim();
                              if (!books.containsKey(title)) {
                                books[title] = {
                                  'title': title,
                                  'totalPages': reading.totalPages,
                                  'pagesRead': 0,
                                  'logs': <ReadingModel>[],
                                };
                              }
                              books[title]!['pagesRead'] =
                                  (books[title]!['pagesRead'] as int) +
                                  reading.pagesRead;
                              (books[title]!['logs'] as List<ReadingModel>).add(
                                reading,
                              );
                              // Update total pages if a newer log has a bigger total
                              if (reading.totalPages >
                                  (books[title]!['totalPages'] as int)) {
                                books[title]!['totalPages'] =
                                    reading.totalPages;
                              }
                            }

                            final bookList = books.values.toList();

                            return ListView.builder(
                              itemCount: bookList.length,
                              itemBuilder: (context, index) {
                                final book = bookList[index];
                                final int pagesRead = book['pagesRead'] as int;
                                final int totalPages =
                                    book['totalPages'] as int;
                                final List<ReadingModel> logs =
                                    book['logs'] as List<ReadingModel>;

                                double progress =
                                    pagesRead /
                                    (totalPages > 0 ? totalPages : 1);
                                bool isFinished = progress >= 1.0;

                                final List<String> allNotes = logs
                                    .map((l) => l.notes)
                                    .where((n) => n.trim().isNotEmpty)
                                    .toList();

                                return InkWell(
                                  onTap: () => _showUpdateProgressDialog(
                                    context,
                                    book['title'] as String,
                                    pagesRead,
                                    totalPages,
                                  ),
                                  child: Card(
                                    margin: EdgeInsets.only(bottom: 12.h),
                                    child: Padding(
                                      padding: EdgeInsets.all(16.0.w),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  book['title'] as String,
                                                  style: TextStyle(
                                                    fontSize: 18.sp,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (isFinished)
                                                    Icon(
                                                      Icons.star,
                                                      color: Colors.amber,
                                                    ),
                                                  PopupMenuButton<String>(
                                                    onSelected: (value) {
                                                      if (value == 'edit') {
                                                        _showEditBookDialog(
                                                          context,
                                                          book['title']
                                                              as String,
                                                        );
                                                      } else if (value ==
                                                          'delete') {
                                                        context
                                                            .read<
                                                              ReadingCubit
                                                            >()
                                                            .deleteBook(
                                                              book['title']
                                                                  as String,
                                                            );
                                                      }
                                                    },
                                                    itemBuilder:
                                                        (
                                                          BuildContext context,
                                                        ) => [
                                                          PopupMenuItem(
                                                            value: 'edit',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.edit,
                                                                  size: 18,
                                                                ),
                                                                SizedBox(
                                                                  width: 8.w,
                                                                ),
                                                                Text(
                                                                  'تعديل الاسم',
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          PopupMenuItem(
                                                            value: 'delete',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.delete,
                                                                  color: Colors
                                                                      .red,
                                                                  size: 18,
                                                                ),
                                                                SizedBox(
                                                                  width: 8.w,
                                                                ),
                                                                Text(
                                                                  'حذف السجل',
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .red,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 8.h),
                                          isFinished
                                              ? Text(
                                                  'تم إنهاء الكتاب!',
                                                  style: TextStyle(
                                                    color: Colors.green[300],
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'قرأت $pagesRead من $totalPages صفحة',
                                                    ),
                                                    Text(
                                                      '${(progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                                                    ),
                                                  ],
                                                ),
                                          SizedBox(height: 8.h),
                                          LinearProgressIndicator(
                                            value: progress,
                                            backgroundColor: Colors.grey[800],
                                            color: Colors.blueAccent,
                                            minHeight: 8,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          if (allNotes.isNotEmpty) ...[
                                            SizedBox(height: 16.h),
                                            Container(
                                              padding: EdgeInsets.all(12.w),
                                              decoration: BoxDecoration(
                                                color: Theme.of(
                                                  context,
                                                ).cardColor.withOpacity(0.5),
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: Colors.blueAccent
                                                      .withOpacity(0.3),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.lightbulb,
                                                        size: 16,
                                                        color: Colors.amber,
                                                      ),
                                                      SizedBox(width: 8.w),
                                                      Text(
                                                        'الفوائد والملاحظات',
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 14.sp,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  ...allNotes
                                                      .map(
                                                        (note) => Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                bottom: 4.h,
                                                              ),
                                                          child: Text(
                                                            '• $note',
                                                            style: TextStyle(
                                                              fontSize: 13.sp,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                      .toList(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        }
        return Center(child: CircularProgressIndicator());
      },
    );
  }

  void _showLogReadingDialog(BuildContext context) {
    final titleController = TextEditingController();
    final readController = TextEditingController();
    final totalController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل قراءة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'اسم الكتاب'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: readController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الصفحات المقروءة اليوم',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: totalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'إجمالي صفحات الكتاب',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'فوائد وملاحظات (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                context.read<ReadingCubit>().logReading(
                  bookTitle: titleController.text,
                  pagesRead: int.tryParse(readController.text) ?? 0,
                  totalPages: int.tryParse(totalController.text) ?? 1,
                  notes: notesController.text.trim(),
                );
              }
              Navigator.pop(ctx);
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showUpdateProgressDialog(
    BuildContext context,
    String bookTitle,
    int currentPagesRead,
    int totalPages,
  ) {
    final pageController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تحديث إنجاز: $bookTitle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'أنت الآن عند الصفحة $currentPagesRead من $totalPages',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: pageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'إلى أي صفحة وصلت الآن؟',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'أضف فوائد أو ملاحظات جديدة (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final newPage =
                  int.tryParse(pageController.text) ?? currentPagesRead;
              final diff = newPage - currentPagesRead;

              if (diff > 0 || notesController.text.isNotEmpty) {
                context.read<ReadingCubit>().logReading(
                  bookTitle: bookTitle,
                  pagesRead: diff > 0 ? diff : 0,
                  totalPages: totalPages,
                  notes: notesController.text.trim(),
                );
              }
              Navigator.pop(ctx);
            },
            child: Text('تحديث'),
          ),
        ],
      ),
    );
  }

  void _showEditBookDialog(BuildContext context, String currentTitle) {
    final titleController = TextEditingController(text: currentTitle);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تعديل اسم الكتاب'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'الاسم الجديد'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty &&
                  titleController.text.trim() != currentTitle) {
                context.read<ReadingCubit>().renameBook(
                  currentTitle,
                  titleController.text,
                );
              }
              Navigator.pop(ctx);
            },
            child: Text('تعديل'),
          ),
        ],
      ),
    );
  }
}

class _QuranView extends StatelessWidget {
  const _QuranView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranLoaded) {
          return Padding(
            padding: EdgeInsets.all(16.0.w),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showLogQuranDialog(context),
                  icon: Icon(Icons.add),
                  label: Text('تسجيل قراءة ورد قرآني'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                SizedBox(height: 24.h),
                Expanded(
                  child: state.quranLogs.isEmpty
                      ? Center(child: Text('لم يُسجل أي ورد بعد'))
                      : ListView.builder(
                          itemCount: state.quranLogs.length,
                          itemBuilder: (context, index) {
                            final log = state.quranLogs[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 12.h),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.teal,
                                  child: Icon(
                                    Icons.auto_stories,
                                    color: AppTheme.textColor,
                                  ),
                                ),
                                title: Text(
                                  log.surahName.isNotEmpty
                                      ? 'سورة ${log.surahName}'
                                      : 'ورد قرآني',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 4.h),
                                    if (log.stoppedAtPage > 0)
                                      Text(
                                        'توقفت عند صفحة: ${log.stoppedAtPage}',
                                        style: TextStyle(
                                          color: Colors.blueAccent,
                                        ),
                                      ),
                                    if (log.wirdsRead > 0)
                                      Text('قرأت ${log.wirdsRead} أوراد/صفحات'),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'التاريخ: ${log.date.day}/${log.date.month}/${log.date.year}',
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      log.withTafsir
                                          ? '✨ شملت قراءة التفسير'
                                          : 'قراءة تلاوة فقط',
                                      style: TextStyle(
                                        color: log.withTafsir
                                            ? Colors.amber[700]
                                            : Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => context
                                      .read<QuranCubit>()
                                      .deleteQuranLog(log.id),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        }
        return Center(child: CircularProgressIndicator());
      },
    );
  }

  void _showLogQuranDialog(BuildContext context) {
    final wirdController = TextEditingController();
    final surahController = TextEditingController();
    final pageController = TextEditingController();
    bool withTafsir = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setState) => AlertDialog(
          title: Text('تسجيل ورد قرآني'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: surahController,
                  decoration: const InputDecoration(
                    labelText: 'اسم السورة (اختياري)',
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: pageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'توقفت عند الصفحة رقم (اختياري)',
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: wirdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'عدد الأوراد / الصفحات المقروءة (اختياري)',
                  ),
                ),
                SizedBox(height: 16.h),
                CheckboxListTile(
                  title: Text('بصحبة قراءة التفسير؟'),
                  value: withTafsir,
                  onChanged: (val) {
                    setState(() => withTafsir = val ?? false);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final wirds = int.tryParse(wirdController.text) ?? 0;
                final page = int.tryParse(pageController.text) ?? 0;
                if (wirds > 0 || surahController.text.isNotEmpty || page > 0) {
                  context.read<QuranCubit>().addQuranLog(
                    wirdsRead: wirds,
                    withTafsir: withTafsir,
                    surahName: surahController.text.trim(),
                    stoppedAtPage: page,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
