import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/checkinternet.dart';
import 'package:image_picker/image_picker.dart';

class Crud {
  MyServices myServices = Get.find();

  Map<String, String> get _headers {
    final token = myServices.sharedPreferences.getString("token");
    final headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
    };
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  // ------------------- HANDLE RESPONSE -------------------
  Either<StatusRequest, Map<String, dynamic>> _handleResponse(
    http.Response response,
  ) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final body = jsonDecode(response.body);
        return Right(Map<String, dynamic>.from(body));
      } catch (_) {
        return Left(StatusRequest.serverfailure);
      }
    }

    switch (response.statusCode) {
      case 401:
        return Left(StatusRequest.unauthorized);
      case 403:
        return Left(StatusRequest.forbidden);
      case 404:
        return Left(StatusRequest.notfound);
      case 500:
      case 502:
      case 503:
        return Left(StatusRequest.serverfailure);
      default:
        return Left(StatusRequest.failure);
    }
  }

  // ------------------- REFRESH TOKEN -------------------
  Future<bool> refreshTokenIfNeeded() async {
    final refreshToken = myServices.sharedPreferences.getString(
      'refresh_token',
    );
    if (refreshToken == null) return false;

    try {
      final response = await http.post(
        Uri.parse(ApiLinks.refreshToken),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = Map<String, dynamic>.from(jsonDecode(response.body));
        if (data['status'] == 'success') {
          myServices.sharedPreferences.setString(
            'token',
            data['data']['access_token'],
          );
          myServices.sharedPreferences.setString(
            'refresh_token',
            data['data']['refresh_token'],
          );
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  Future<Either<StatusRequest, Map<String, dynamic>>> _retryIfUnauthorized(
    Future<Either<StatusRequest, Map<String, dynamic>>> Function() request,
  ) async {
    var result = await request();
    if (result.isLeft() &&
        result.swap().getOrElse(() => StatusRequest.failure) ==
            StatusRequest.unauthorized) {
      bool refreshed = await refreshTokenIfNeeded();
      if (refreshed) {
        result = await request();
      }
    }
    return result;
  }

  // ------------------- POST -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postData(
    String url,
    Map<String, dynamic> data ,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        final response = await http
            .post(Uri.parse(url), headers: _headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 12));

        return _handleResponse(response);
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is HttpException) return Left(StatusRequest.serverfailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- GET -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> getData(
    String url,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        final response = await http
            .get(Uri.parse(url), headers: _headers)
            .timeout(const Duration(seconds: 10));

        return _handleResponse(response);
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  Future<Either<StatusRequest, Map<String, dynamic>>> getDataparam(
    String baseUrl, {
    Map<String, dynamic>? params,
  }) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        final uri = Uri.parse(baseUrl).replace(
          queryParameters: params?.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        );

        final response = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 10));

        return _handleResponse(response);
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- PUT -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> putData(
    String url,
    Map<String, dynamic> data,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        final response = await http
            .put(Uri.parse(url), headers: _headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 12));

        return _handleResponse(response);
      } catch (_) {
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- DELETE -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> deleteData(
    String url,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        final response = await http
            .delete(Uri.parse(url), headers: _headers)
            .timeout(const Duration(seconds: 10));

        return _handleResponse(response);
      } catch (_) {
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------New POST MULTIPART -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postMultiparts(
  String url,
  Map<String, String> fields,
  Map<String, List<File>> files, // 👈 هنا التعديل
) async {
  return _retryIfUnauthorized(() async {
    try {
      if (!await checkInternet()) {
        return Left(StatusRequest.offlinefailure);
      }

      var request = http.MultipartRequest("POST", Uri.parse(url));
      request.headers.addAll(_headers);
      request.fields.addAll(fields);

      for (var entry in files.entries) {
        for (var file in entry.value) {
          if (await file.exists()) {
            request.files.add(
              await http.MultipartFile.fromPath(
                entry.key, // images
                file.path,
              ),
            );
          }
        }
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      final result = _handleResponse(response);
      return result.map((map) => Map<String, dynamic>.from(map));
    } catch (e) {
      print("Multipart error: $e");
      return Left(StatusRequest.failure);
    }
  });
}

  // ------------------- MULTIPART -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postMultipart(
    String url,
    Map<String, String> fields,
    Map<String, File> files,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        var request = http.MultipartRequest("POST", Uri.parse(url));
        request.headers.addAll(_headers);
        request.fields.addAll(fields);

        for (var entry in files.entries) {
          if (await entry.value.exists()) {
            request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path),
            );
          }
        }

        final streamed = await request.send();
        final response = await http.Response.fromStream(streamed);

        final result = _handleResponse(response);
        return result.map((map) => Map<String, dynamic>.from(map));
      } catch (e) {
        print("Multipart error: $e");
        return Left(StatusRequest.failure);
      }
    });
  }

  Future<Either<StatusRequest, Map<String, dynamic>>> postWithOneFilePart(
    String url, {
    required Map<String, String> fields,
    required XFile? file,
  }) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) return Left(StatusRequest.offlinefailure);

        var request = http.MultipartRequest("POST", Uri.parse(url));
        request.headers.addAll(_headers);
        request.fields.addAll(fields);

        if (file != null) {
          request.files.add(
            await http.MultipartFile.fromPath("file", file.path),
          );
        }

        final streamed = await request.send();
        final response = await http.Response.fromStream(streamed);

        final result = _handleResponse(response);
        return result.map((map) => Map<String, dynamic>.from(map));
      } catch (e) {
        print("Multipart error: $e");
        return Left(StatusRequest.failure);
      }
    });
  }
}



// class Crud {
//   MyServices myServices = Get.find();

//   Map<String, String> get _headers {
//     final token = myServices.sharedPreferences.getString("token");
//     // print("token: $token");
//     final headers = {
//       "Accept": "application/json",
//       "Content-Type": "application/json",
//     };
//     if (token != null && token.isNotEmpty) {
//       headers["Authorization"] = "Bearer $token";
//     }
//     return headers;
//   }

//   // -------------------  HANDLE RESPONSE  -------------------
//   Either<StatusRequest, Map<String, dynamic>> _handleResponse(
//     http.Response response,
//   ) {
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       try {
//         final body = jsonDecode(response.body);
//         return Right(body);
//       } catch (_) {
//         return Left(StatusRequest.serverfailure);
//       }
//     }

//     switch (response.statusCode) {
//       case 401:
//         return Left(StatusRequest.unauthorized);
//       case 403:
//         return Left(StatusRequest.forbidden);
//       case 404:
//         return Left(StatusRequest.notfound);
//       case 500:
//       case 502:
//       case 503:
//         return Left(StatusRequest.serverfailure);
//       default:
//         return Left(StatusRequest.failure);
//     }
//   }

//   Future<bool> refreshTokenIfNeeded() async {
//     final refreshToken = myServices.sharedPreferences.getString(
//       'refresh_token',
//     );
//     if (refreshToken == null) return false;

//     try {
//       final response = await http.post(
//         Uri.parse(AppLink.refreshToken),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'refresh_token': refreshToken}),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           myServices.sharedPreferences.setString(
//             'token',
//             data['data']['access_token'],
//           );
//           myServices.sharedPreferences.setString(
//             'refresh_token',
//             data['data']['refresh_token'],
//           );
//           return true;
//         }
//       }
//     } catch (_) {}

//     return false;
//   }

//   Future<Either<StatusRequest, Map>> _retryIfUnauthorized(
//     Future<Either<StatusRequest, Map>> Function() request,
//   ) async {
//     var result = await request();
//     if (result.isLeft() &&
//         result.swap().getOrElse(() => StatusRequest.failure) ==
//             StatusRequest.unauthorized) {
//       bool refreshed = await refreshTokenIfNeeded();
//       if (refreshed) {
//         result = await request();
//       }
//     }
//     return result;
//   }

//   // -------------------  POST (JSON) -------------------
//   Future<Either<StatusRequest, Map>> postData(
//     String url,
//     Map<String, dynamic> data,
//   ) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       final response = await http
//           .post(Uri.parse(url), headers: _headers, body: jsonEncode(data))
//           .timeout(const Duration(seconds: 12));

//       return _handleResponse(response);
//     } catch (e) {
//       if (e is SocketException) return Left(StatusRequest.offlinefailure);
//       if (e is HttpException) return Left(StatusRequest.serverfailure);
//       if (e is TimeoutException) return Left(StatusRequest.timeout);
//       return Left(StatusRequest.failure);
//     }
//   }

//   // -------------------  GET -------------------
//   Future<Either<StatusRequest, Map>> getData(String url) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }
//       final response = await http
//           .get(Uri.parse(url), headers: _headers)
//           .timeout(const Duration(seconds: 10));

//       return _handleResponse(response);
//     } catch (e) {
//       if (e is SocketException) return Left(StatusRequest.offlinefailure);
//       if (e is TimeoutException) return Left(StatusRequest.timeout);
//       return Left(StatusRequest.failure);
//     }
//   }

//   Future<Either<StatusRequest, Map>> getDataparam(
//     String baseUrl, {
//     Map<String, dynamic>? params,
//   }) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       // ---- BUILD URL WITH QUERY PARAMETERS ----
//       final uri = Uri.parse(baseUrl).replace(
//         queryParameters: params?.map(
//           (key, value) => MapEntry(key, value.toString()),
//         ),
//       );

//       print("GET URL: $uri"); // Debug print

//       final response = await http
//           .get(uri, headers: _headers)
//           .timeout(const Duration(seconds: 10));

//       return _handleResponse(response);
//     } catch (e) {
//       if (e is SocketException) return Left(StatusRequest.offlinefailure);
//       if (e is TimeoutException) return Left(StatusRequest.timeout);
//       return Left(StatusRequest.failure);
//     }
//   }

//   // -------------------  PUT (JSON) -------------------
//   Future<Either<StatusRequest, Map>> putData(
//     String url,
//     Map<String, dynamic> data,
//   ) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       final response = await http
//           .put(Uri.parse(url), headers: _headers, body: jsonEncode(data))
//           .timeout(const Duration(seconds: 12));

//       return _handleResponse(response);
//     } catch (_) {
//       return Left(StatusRequest.failure);
//     }
//   }

//   // -------------------  DELETE -------------------
//   Future<Either<StatusRequest, Map>> deleteData(String url) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       final response = await http
//           .delete(Uri.parse(url), headers: _headers)
//           .timeout(const Duration(seconds: 10));

//       return _handleResponse(response);
//     } catch (_) {
//       return Left(StatusRequest.failure);
//     }
//   }

//   // -------------------  MULTIPART -------------------
//   Future<Either<StatusRequest, Map<String, dynamic>>> postMultipart(
//     String url,
//     Map<String, String> fields,
//     Map<String, File> files,
//   ) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       var uri = Uri.parse(url);
//       var request = http.MultipartRequest("POST", uri);

//       if (myServices.sharedPreferences != null) {
//         request.headers["Authorization"] =
//             "Bearer ${myServices.sharedPreferences!.getString("token")}";
//       }

//       request.fields.addAll(fields);

//       for (var entry in files.entries) {
//         if (await entry.value.exists()) {
//           request.files.add(
//             await http.MultipartFile.fromPath(entry.key, entry.value.path),
//           );
//         }
//       }

//       final streamed = await request.send();
//       final response = await http.Response.fromStream(streamed);

//       return _handleResponse(response);
//     } catch (e) {
//       return Left(StatusRequest.failure);
//     }
//   }

//   Future<Either<StatusRequest, Map<String, dynamic>>> postWithOneFilePart(
//     String url, {
//     required Map<String, String> fields,
//     required XFile? file,
//   }) async {
//     try {
//       if (!await checkInternet()) {
//         return Left(StatusRequest.offlinefailure);
//       }

//       var uri = Uri.parse(url);
//       var request = http.MultipartRequest("POST", uri);

//       if (myServices.sharedPreferences != null) {
//         request.headers["Authorization"] =
//             "Bearer ${myServices.sharedPreferences!.getString("token")}";
//       }

//       // Add fields
//       request.fields.addAll(fields);

//       // Add file if exists
//       if (file != null) {
//         request.files.add(await http.MultipartFile.fromPath("file", file.path));
//       }

//       // Send
//       final streamed = await request.send();
//       final response = await http.Response.fromStream(streamed);

//       return _handleResponse(response);
//     } catch (e) {
//       print("Multipart error: $e");
//       return Left(StatusRequest.failure);
//     }
//   }
// }




// import 'dart:convert';
// import 'dart:io';
// import 'package:dartz/dartz.dart';
// import 'package:user/core/class/StatusRequest.dart';
// import 'package:user/core/functions/checkinternet.dart';
// import 'package:http/http.dart' as http;

// class Crud {
//   Future<Either<StatusRequest, Map>> postData(String linkurl, Map data) async {
//   try {
//     if (await checkInternet()) {
//       var response = await http.post(
//         Uri.parse(linkurl),
//         body: data,
//         headers: {
//           "Accept": "application/json",
//           "Content-Type": "application/x-www-form-urlencoded",
//         },
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         try {
//           Map responsebody = jsonDecode(response.body);
//           return responsebody.isNotEmpty
//               ? Right(responsebody)
//               : Left(StatusRequest.failure);
//         } catch (e) {
//           print("JSON Decode Error: $e");
//           return Left(StatusRequest.serverfailure);
//         }
//       } else {
//         print("Server Error: ${response.statusCode}");
//         return Left(StatusRequest.serverfailure);
//       }
//     } else {
//       print("No Internet Connection");
//       return Left(StatusRequest.offlinefailure);
//     }
//   } catch (e) {
//     print("Crud Error: $e");
//     return Left(StatusRequest.failure);
//   }
// }

// // NEW: Multipart POST (for files)
//   Future<Either<StatusRequest, Map<String, dynamic>>> postMultipart(
//     String link,
//     Map<String, String> fields,
//     Map<String, File> files,
//   ) async {
//     try {
//       var uri = Uri.parse(link);
//       var request = http.MultipartRequest('POST', uri);

//       // Add text fields
//       request.fields.addAll(fields);

//       // Add files
//       for (var entry in files.entries) {
//         if (await entry.value.exists()) {
//           request.files.add(await http.MultipartFile.fromPath(
//             entry.key,
//             entry.value.path,
//             filename: entry.value.path.split('/').last,
//           ));
//         }
//       }

//       var streamedResponse = await request.send();
//       var response = await http.Response.fromStream(streamedResponse);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         var responseBody = jsonDecode(response.body);
//         return Right(responseBody);
//       } else {
//         return Left(StatusRequest.serverfailure);
//       }
//     } catch (e) {
//       return Left(StatusRequest.offlinefailure);
//     }
//   }

// }


// import 'dart:convert';
// import 'package:dartz/dartz.dart';
// import 'package:ecommerce/core/class/StatusRequest.dart';
// import 'package:ecommerce/core/functions/checkinternet.dart';
// import 'package:http/http.dart' as http;
// import 'cookie_helper.dart'; // الكلاس اللي فوق

// class Crud {
//   Future<Either<StatusRequest, Map>> postdata(
//       String linkurl, Map data) async {
//     try {
//       if (await checkInternet()) {
//         print('---------1--------');

//         // أولاً: هات الكوكي من WebView
//         String? testCookie = await CookieHelper.getTestCookie(linkurl);
//         print("Cookie from WebView: $testCookie");

//         var response = await http.post(
//           Uri.parse(linkurl),
//           body: data,
//           headers: {
//             "Accept": "application/json",
//             "Content-Type": "application/x-www-form-urlencoded",
//             "User-Agent":
//                 "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
//                 "(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
//             if (testCookie != null) "Cookie": "__test=$testCookie",
//           },
//         );

//         print('---------2--------');
//         print(response.body);
//         print('---------3--------');

//         if (response.statusCode == 200 || response.statusCode == 201) {
//           Map responsebody = jsonDecode(response.body);
//           print('--------5---------');
//           print(responsebody);
//           print('--------6---------');
//           return responsebody.isNotEmpty
//               ? Right(responsebody)
//               : Left(StatusRequest.failure);
//         } else {
//           return Left(StatusRequest.serverfailure);
//         }
//       } else {
//         return Left(StatusRequest.offlinefailure);
//       }
//     } catch (e) {
//       print("Error in postdata: $e");
//       return Left(StatusRequest.failure);
//     }
//   }
// }




// import 'dart:convert';
// import 'package:dartz/dartz.dart';
// import 'package:ecommerce/core/class/StatusRequest.dart';
// import 'package:ecommerce/core/functions/checkinternet.dart';
// import 'package:http/http.dart' as http;

// class Crud {
//   Future<Either<StatusRequest, Map>> postdata(String linkurl, Map data) async {
//     try {
//       if (await checkInternet()) {
//         print('---------1--------');
//         var response = await http.post(
//           Uri.parse(linkurl),
//           body: data,
//           headers: {
//             "Accept": "application/json",
//             "Content-Type": "application/x-www-form-urlencoded",
//             "User-Agent":
//                 "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
//                 "(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
//             "X-Requested-With": "XMLHttpRequest",
//             "Access-Control-Allow-Origin": "*",
//             "Access-Control-Allow-Credentials": "true",
//             "Access-Control-Allow-Methods": "GET,HEAD,OPTIONS,POST,PUT",
//             "Access-Control-Allow-Headers":
//                 "Access-Control-Allow-Headers, Origin,Accept, X-Requested-With, Content-Type, Access-Control-Request-Method, Access-Control-Request-Headers",
//           },
//         );
//         print('---------2--------');
//         print(response.body);
//         print('---------3--------');
//         if (response.statusCode == 200 || response.statusCode == 201) {
//           print('---------4--------');
//           Map responsebody = jsonDecode(response.body);
//           print('--------5---------');
//           print(responsebody);
//           print('--------6---------');
//           return responsebody.isNotEmpty
//               ? Right(responsebody)
//               : Left(StatusRequest.failure);
//         } else {
//           return Left(StatusRequest.serverfailure);
//         }
//       } else {
//         return Left(StatusRequest.offlinefailure);
//       }
//     } catch (e) {
//       return Left(StatusRequest.failure);
//     }
//   }
// }
