final memory = <String, String>{};

String? readStored(String key) => memory[key];

void writeStored(String key, String value) => memory[key] = value;
