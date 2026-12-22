import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_book_app/product/NetworkPicture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_book_app/cubit/BookAddRemoveCubit.dart';
import 'package:flutter_book_app/cubit/MyBookReadScreenCubit.dart';
import 'package:flutter_book_app/cubit/UserBookActionCubit.dart';
import 'package:flutter_book_app/model/Book.dart';
import 'package:flutter_book_app/product/BookDesignDecoration.dart';
import 'package:flutter_book_app/product/LoadError.dart';
import 'package:flutter_book_app/product/RatingDialog.dart';
import 'package:flutter_book_app/util/ProductColor.dart';
import 'package:flutter_book_app/util/ResponsiveDesign.dart';
import 'package:logger/logger.dart';

import '../httprequest/ApiClient.dart';
import '../httprequest/HttpRequestBook.dart';

class BookDetailPage extends StatefulWidget {
  final Book book;
  final double imgWidth = 200;
  final double imgHeight = 300;

  BookDetailPage({super.key, required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  var log = Logger(printer: PrettyPrinter(colors: false));
  bool isLoading = true;
  bool isBookRead = false;

  String? error;

  @override
  void initState() {
    super.initState();
    _retrieveUserReadThisBook();
  }

  Future<void> _retrieveUserReadThisBook() async {
    try {
      isBookRead = await HttpRequestBook.isBookReadByUser(widget.book.id);
      error = null;
    } on ApiException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    _updateBookAddRemoveCubitValue();
    setState(() => isLoading = false);
  }

  void _retry() {
    setState(() => isLoading = true);
    _retrieveUserReadThisBook();
  }

  _updateBookAddRemoveCubitValue() {
    context.read<BookAddRemoveCubit>().updateBookReadValue(isBookRead);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.name)),
      backgroundColor: ProductColor.darkWhite,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? LoadError(message: error!, onRetry: _retry)
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 10.0, right: 10, bottom: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: NetworkPicture(
                                url: widget.book.imgUrl,
                                icon: Icons.menu_book,
                                width: widget.imgWidth,
                                height: widget.imgHeight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: ContainerWithBoxDecoration(
                            child: _BigCardDesign(
                              book: widget.book,
                              isBookRead: isBookRead,
                              isLoading: isLoading,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ]),
              ),
            ),
    );
  }
}

class _BigCardDesign extends StatelessWidget {
  final Book book;
  final bool connectionIsNotCreated = true;
  final bool isBookRead;
  final bool isLoading;

  _BigCardDesign(
      {required this.book, required this.isBookRead, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // padding: const EdgeInsets.all(30),
      padding: const EdgeInsets.all(30),
      child: Column(
          // crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            getBookHeader(),
            Column(children: [
              const SizedBox(height: 10),
              getReview(),
              const SizedBox(height: 25),
              getAuthorData(),
              const SizedBox(height: 45),
            ]),
            SizedBox(width: 250, child: getButton())
          ]),
    );
  }

  Column getReview() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            getBookRatingShape(book.point),
          ],
        ),
        getReviewText(book.totalRead),
      ],
    );
  }

  SizedBox getBookHeader() {
    return SizedBox(
      height: 50,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _TextForBigCardDesign(
              textAlign: TextAlign.center,
              text: book.name,
              textSize: book.name.length <= 20 ? 25 : 20,
              textColor: ProductColor.black,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );
  }

  Column getAuthorData() {
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TextForBigCardDesign(
                textAlign: TextAlign.center,
                text: tr("Author: {0}",
                    ["${book.author.name} ${book.author.lastname}"]),
                textSize: 17,
                textColor: ProductColor.black,
                fontWeight: FontWeight.bold),
          ],
        ),
        const SizedBox(height: 15),
        getBookDesc(),
      ],
    );
  }

  Container getBookDesc() {
    bool descIsEmpty = book.desc.isEmpty;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: ProductColor.darkWhite,
      ),
      width: ResponsiveDesign.width(),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              top: descIsEmpty ? 50 : 10,
              bottom: 10,
              right: 10,
              left: 10,
            ),
            child: _TextForBigCardDesign(
                text: descIsEmpty ? "- - -" : book.desc,
                textAlign: descIsEmpty ? TextAlign.center : TextAlign.start,
                textSize: 17,
                textColor: ProductColor.darkGrey,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget getButton() {
    return BlocBuilder<BookAddRemoveCubit, bool>(builder: (context, state) {
      if (state == true) {
        return _RemoveReadBookButton(bookId: book.id);
      }
      return _AddAsReadButton(bookId: book.id);
    });
  }
}

class _RemoveReadBookButton extends StatefulWidget {
  final int bookId;

  const _RemoveReadBookButton({required this.bookId});

  @override
  State<_RemoveReadBookButton> createState() => _RemoveReadBookButtonState();
}

class _RemoveReadBookButtonState extends State<_RemoveReadBookButton> {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        final removed = await ApiClient.tryAction(() => context
            .read<UserBookActionCubit>()
            .destroyUserReadBookConnection(widget.bookId));
        if (!removed || !context.mounted) return;
        context.read<BookAddRemoveCubit>().updateBookReadValue(false);
        context.read<MyReadBookScreenCubit>().updateBookList();
      },
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        )),
        backgroundColor:
            WidgetStateColor.resolveWith((states) => ProductColor.red),
        foregroundColor:
            WidgetStateColor.resolveWith((states) => ProductColor.white),
      ),
      child: Text(
        tr("Remove Book"),
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}

class _AddAsReadButton extends StatefulWidget {
  final int bookId;

  const _AddAsReadButton({required this.bookId});

  @override
  State<_AddAsReadButton> createState() => _AddAsReadButtonState();
}

class _AddAsReadButtonState extends State<_AddAsReadButton> {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        final rate = await showRatingDialog(context);
        if (rate == null || !context.mounted) return;
        final added = await ApiClient.tryAction(() => context
            .read<UserBookActionCubit>()
            .createUserReadBookConnection(widget.bookId, rate));
        if (!added || !context.mounted) return;
        context.read<BookAddRemoveCubit>().updateBookReadValue(true);
        context.read<MyReadBookScreenCubit>().updateBookList();
      },
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        )),
        backgroundColor:
            WidgetStateColor.resolveWith((states) => ProductColor.green),
        foregroundColor:
            WidgetStateColor.resolveWith((states) => ProductColor.white),
      ),
      child: Text(
        tr("Add Book"),
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}

class _TextForBigCardDesign extends StatelessWidget {
  final String text;
  final Color textColor;
  final FontWeight fontWeight;
  final double textSize;
  final TextAlign textAlign;

  const _TextForBigCardDesign(
      {required this.text,
      required this.textColor,
      required this.fontWeight,
      required this.textSize,
      required this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(text,
        textAlign: textAlign,
        style: TextStyle(
            fontSize: textSize, fontWeight: fontWeight, color: textColor));
  }
}
