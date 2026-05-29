import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/repository_exception.dart';

abstract class BaseRepository {
  const BaseRepository();

  Stream<T> guardStream<T>(Stream<T> source, {String operation = 'stream'}) {
    return source.handleError((error, stack) {
      if (error is FirebaseException) {
        throw RepositoryException(
          'Firestore $operation failed (${error.code})',
          cause: error.message,
        );
      }
      throw RepositoryException('Repository $operation failed', cause: error);
    });
  }

  Future<T> guardFuture<T>(
    Future<T> source, {
    String operation = 'operation',
  }) async {
    try {
      return await source;
    } on FirebaseException catch (e) {
      throw RepositoryException(
        'Firestore $operation failed (${e.code})',
        cause: e.message,
      );
    } catch (e) {
      throw RepositoryException('Repository $operation failed', cause: e);
    }
  }
}
