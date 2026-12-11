final _emailRegex = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');

bool emailValid(String value) => _emailRegex.hasMatch(value.trim());
