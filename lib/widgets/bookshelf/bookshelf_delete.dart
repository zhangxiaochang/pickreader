import 'dart:io';

import 'package:modu_reader/config/shared_preference_provider.dart';
import 'package:modu_reader/dao/book.dart';
import 'package:modu_reader/l10n/modu_strings.dart';
import 'package:modu_reader/models/book.dart';
import 'package:modu_reader/providers/book_list.dart';
import 'package:modu_reader/providers/sync.dart';
import 'package:modu_reader/service/book_local_sources.dart';
import 'package:modu_reader/utils/app_motion.dart';
import 'package:modu_reader/utils/log/common.dart';
import 'package:modu_reader/utils/toast/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<bool> confirmAndDeleteBooksFromBookshelf(
  BuildContext context,
  WidgetRef ref,
  Iterable<Book> books,
) async {
  final list = books.toList(growable: false);
  if (list.isEmpty) return false;

  var deleteCloud = false;
  final confirmed = await showDialog<bool>(
        animationStyle: AppMotion.style,
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(list.length == 1
              ? ModuStrings.text(dialogContext, '删除书籍', 'Delete book')
              : ModuStrings.format(
                  dialogContext, '删除 {count} 本书', 'Delete {count} books',
                  values: {'count': list.length})),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              list.any((book) => book.isLinked)
                  ? ModuStrings.text(
                      dialogContext,
                      '确定删除所选书籍吗？将删除书架记录、封面及默读内的副本。原位添加的外部原书会保留。',
                      'Delete the selected books, covers and copies stored in Modu? External originals added in place are kept.')
                  : (list.length == 1
                      ? ModuStrings.format(
                          dialogContext,
                          '确定删除《{title}》吗？书籍文件也会被删除。',
                          'Delete “{title}”? The book file will also be deleted.',
                          values: {'title': list.first.title})
                      : ModuStrings.format(
                          dialogContext,
                          '确定删除所选 {count} 本书吗？书籍文件也会被删除。',
                          'Delete the {count} selected books? Their files will also be deleted.',
                          values: {'count': list.length}))),
            if (Prefs().webdavStatus)
              StatefulBuilder(
                  builder: (context, setState) => CheckboxListTile(
                        value: deleteCloud,
                        onChanged: (value) =>
                            setState(() => deleteCloud = value ?? false),
                        title: Text(ModuStrings.text(
                            context, '同时删除云端副本', 'Also delete cloud copies')),
                        subtitle: Text(ModuStrings.text(
                            context,
                            '外部原书保留；离线时在下次同步处理。',
                            'External originals are kept. Offline deletions run on the next sync.')),
                      )),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(ModuStrings.text(dialogContext, '取消', 'Cancel')),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(ModuStrings.text(dialogContext, '删除', 'Delete')),
            ),
          ],
        ),
      ) ??
      false;
  if (!confirmed) return false;

  if (deleteCloud) {
    await ref.read(syncProvider.notifier).queueCloudBookDeletion(list);
  }
  await deleteBooksFromBookshelf(ref, list);
  return true;
}

Future<void> deleteBooksFromBookshelf(
  WidgetRef ref,
  Iterable<Book> books,
) async {
  final list = books.toList(growable: false);
  for (final book in list) {
    await bookDao.setDeleted(book.id, true);
    if (!book.isLinked) await _deleteIfPresent(File(book.fileFullPath));
    await BookSources.forget(book.md5, book.filePath);
    await _deleteIfPresent(File(book.coverFullPath));
  }
  await ref.read(bookListProvider.notifier).refresh();
  AnxToast.show(list.length == 1 ? '书籍已删除' : '已删除 ${list.length} 本书');
}

Future<void> _deleteIfPresent(File file) async {
  try {
    if (await file.exists()) await file.delete();
  } on Object catch (error, stackTrace) {
    AnxLog.severe('Failed to delete ${file.path}: $error\n$stackTrace');
  }
}
