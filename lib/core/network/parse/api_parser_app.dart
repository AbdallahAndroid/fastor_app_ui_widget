import '../../utils/values/tools_string.dart';

String makeString(dynamic v ) => ApiParserApp.parseStringDynamic( v )??"";
int makeInt(dynamic v ) => ApiParserApp.parseIntDynamic( v )??0;
double makeDouble(dynamic v ) => ApiParserApp.parseDoubleOrInt( v )??0;
bool makeBoolean(dynamic v ) => ApiParserApp.parseBooleanDynamic( v )??false ;


String? makeStringNullable(dynamic v ) => ApiParserApp.parseStringDynamic( v )??null;
int? makeIntNullable(dynamic v ) => ApiParserApp.parseIntNullable( v );
double? makeDoubleNullable(dynamic v ) => ApiParserApp.parseDoubleNullable( v );

T? makeObject<T>(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
    ) => value is Map<String, dynamic> ? fromJson(value) : null;

List<T> makeList<T>(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
    ) => value is List
    ? value.whereType<Map<String, dynamic>>().map(fromJson).toList()
    : <T>[];

List<String> makeStringList(dynamic value) =>
    value is List ? value.map(makeString).toList() : const [];



/// api parse status, or boolean, or double as string format
class ApiParserApp {


  //------------------------------------------------------------------ search

  /**
      exmaple
      final String? directName = searchForStringWithDifferentKeys(
      json,
      ['store_name', 'storeName', 'shop_name', 'seller_name'],
      );
   */
  static String? searchForStringWithDifferentKeys(Map<String, dynamic> json, List<String> keys) {
    for (final String key in keys) {
      final String? value = makeStringNullable(json[key])?.trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

//------------------------------------------------------------------ boolean read


  /// "block": "0",  >> means false
  static bool parseBooleanDynamic(dynamic n) {
    if (n == null) return false;
    String value = n.toString().trim();
    //case true
    if (value == "1") return true;
    if (value == "true") return true;
    //default
    return false;
  }


  ///  - example success:
  ///   {
  ///  "status": "success",
  /// "code": 1,
  ///
  ///  - example faild:
  ///  {
  ///  "status": "error",
  ///  "code": 0,
  ///   "message": "Unauthorized"
  ///  }
  ///
  static bool isSuccess(int? n) {
    if (n == null) return false;
    if (n == 0) return false;
    if (n == 1) return true;
    return false;
  }

  /// is True
  static bool isTrue(int? n) {
    return isSuccess(n);
  }

  /// is isFalse
  static bool isFalse(int? n) {
    return !isSuccess(n);
  }

  /// is isFailed
  static bool isFailed(int? n) {
    return !isSuccess(n);
  }

  /// parseBoolean, parameter int
  static bool parseBoolean_int(int? n) {
    return isSuccess(n);
  }


  /// "status": "0",  >> means false
  /// "status": false,  >> means false

  static bool parseBoolean(dynamic? n) {
    if (n == null) return false;

    //case true
    if ( "$n"  == "1") return true;
    if ("$n"  ==  "true") return true;

    /// case false
    if ("$n"  ==  "false") return false;

    //default
    return false;
  }

  //------------------------------------------------------------------ boolean change

  ///used to change status from "favorite" to "unfavorite" and vise versa
  static int verseBooleanZeroToOneAndViseVersa(int? i) {
    if (i == null) return 0;
    if (i == 0) return 1; // change status
    else
      return 0;
  }

  /// convert Boolean To ZeroAndOne
  static int convertBooleanToZeroAndOne(bool? b ) {
    if( b == null ) return 0;
    if( b ) {
      return 1;
    } else {
      return 0;
    }
  }

  //-------------------------------------------------------------------- paginate


  ///1- example totalBar record is 100, while pagiantor is 10
  /// current scaffold is 9
  /// "to" is 10
  ///  >> result false
  ///
  ///2- example totalBar record is 100, while pagiantor is 10
  /// current scaffold is 10
  /// "to" is 10
  ///  >> result true "there is no next pages"
  ///
  ///
  ///
  ///3- example totalBar record is 0 zero, while pagiantor is 10
  /// current scaffold is 1
  /// "to" is 0
  ///  >> result true "there is no next pages"
  ///
  static bool isPaginateLaravelEnd(int? currentPage, int? last_page) {
    if (currentPage == null) return false;
    if (last_page == null) return false;
    /**
     * why write <= not write == ?
     * in case zero record the "to" is zero while current scaffold is "1"
     */
    bool result = last_page <= currentPage;
    // Log.i( "isPaginateLaravelEnd() - currentPage: " + currentPage.toString() +
    //  " /last_page: " + last_page.toString() + " /result: " + result.toString()  );
    return result;
  }

  //--------------------------------------------------------------------- parse double

  /// fix when api return value someTime in "Int" and sometimes in "Double"
  ///  like: { "data": 15 }  or some times return { "data": 13.5 }
  ///  remove command "," if found in at big numbers come from backend
  static double parseDoubleOrInt(dynamic data) {
    if( data  ==  null  ) return 0.0;
    if( data.toString() ==  "null" ) return 0.0;

    String check = data.toString();
    double result = 0.0;

    //fix missed "." dot
    bool isNeedToAddDotCharecter = ToolsString.isContainSingleCharacter(
        mainString: check, charSingle: ".") == false;
    if (isNeedToAddDotCharecter) {
      check = check + ".0";
    }
    String addedDots = check.toString();

    //fix remove all comma ","
    String removedComma = addedDots.replaceAll(RegExp(r','), '');

    result = double.parse(removedComma);
    return result;
  }


  static double? parseDoubleNullable( dynamic d ) {
    if( d == null ) return null;
    if( d.toString() == "null" ) return null;
    return parseDoubleOrInt( d );
  }

  //--------------------------------------------------------------------- parse int


  static int? parseIntNullable( dynamic d ) {
    if( d == null ) return null;
    if( d.toString() == "null" ) return null;
    return parseIntDynamic( d );
  }

  /// parse IntDynamic
  static int parseIntDynamic(dynamic data) {
    if( data  ==  null  ) return 0 ;
    if( data.toString() ==  "null" ) return 0 ;

    String integerString = data.toString();
    // print("parseIntDynamic() - data: $data ");
    //fix missed "." dot
    bool isDoubleValue = ToolsString.isContainSingleCharacter(
        mainString: integerString, charSingle: ".");
    if (isDoubleValue) {
      try {
        String check = data.toString();
        int indexOfDot = check.indexOf(".");
        // print("parseIntDynamic() - indexOfDot: $indexOfDot");
        String beforeDot = check.substring(0, indexOfDot);
        integerString = beforeDot;
        // print("parseIntDynamic() - data: $data /beforeDot: $beforeDot");
      } catch (e) {
        // print("parseIntDynamic() - data: $data /excep: $e");
        integerString = "0";
      }
    }
    try {
      int result = int.parse(integerString);
      // print("parseIntDynamic() - result: $result");
      return result;
    } catch (e) {
      // print("parseIntDynamic() - invalid format");
      return 0;
    }
  }

  //------------------------------------------------------------ parse error

  ///
  /// eample: json return error phone bug
  /// {
  ///     "status": false,
  ///     "message": "The selected phone is invalid.",
  ///     "errors": {
  ///         "phone": [
  ///             "The selected phone is invalid."
  ///         ]
  ///     }
  /// }
  ///
  static String? parseErrorValueFromKey(String keyInArray, Map<String, dynamic> jsonError ) {
    // print("parseErrorValueFromKey() - keyInArray: $keyInArray /jsonError: $jsonError");
    if( jsonError.containsKey( keyInArray) ) {
      var array = jsonError[keyInArray];
      var result = array[0];
      // print("parseErrorValueFromKey() -  result: $result");
      return  result;
    } else {
      return null;
    }
  }

  ///-------------------------------------------------------------- fix empty

  static bool isEmptyArray(dynamic json ) {
    String dataString = "$json";
    bool isEmptyArray = dataString == "[]";
    return isEmptyArray;
  }


  static String? parseStringDynamic( dynamic d ) {
    if( d == null ) return null;
    if( d.toString() == "null" ) return null;
    return d.toString();
  }




}