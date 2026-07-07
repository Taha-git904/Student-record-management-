import 'dart:io';

class Student {
  Student({
    required this.id,
    required this.name,
    required this.age,
    required this.grade,
  });

  final int id;
  String name;
  int age;
  String grade;

  @override
  String toString() {
    return 'ID: $id | Name: $name | Age: $age | Grade: $grade';
  }
}

class StudentManager {
  final List<Student> _students = [];

  bool addStudent({
    required int id,
    required String name,
    required int age,
    required String grade,
  }) {
    if (id <= 0) {
      return false;
    }

    if (_students.any((student) => student.id == id)) {
      return false;
    }

    if (name.trim().isEmpty || age <= 0 || age > 120 || grade.trim().isEmpty) {
      return false;
    }

    _students.add(Student(id: id, name: name.trim(), age: age, grade: grade.trim()));
    return true;
  }

  List<Student> getAllStudents() {
    return List<Student>.from(_students);
  }

  List<Student> searchStudent(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return [];
    }

    return _students.where((student) {
      return student.name.toLowerCase().contains(normalizedQuery) ||
          student.id.toString().contains(normalizedQuery);
    }).toList();
  }

  Student? findStudentById(int id) {
    for (final student in _students) {
      if (student.id == id) {
        return student;
      }
    }
    return null;
  }

  bool updateStudent(
    int id, {
    String? name,
    int? age,
    String? grade,
  }) {
    final student = findStudentById(id);
    if (student == null) {
      return false;
    }

    if (name != null && name.trim().isNotEmpty) {
      student.name = name.trim();
    }

    if (age != null) {
      if (age <= 0 || age > 120) {
        return false;
      }
      student.age = age;
    }

    if (grade != null && grade.trim().isNotEmpty) {
      student.grade = grade.trim();
    }

    return true;
  }

  bool deleteStudent(int id) {
    final student = findStudentById(id);
    if (student == null) {
      return false;
    }

    _students.remove(student);
    return true;
  }
}

void main() {
  final manager = StudentManager();
  final menu = <String>[
    'Student Record Management System',
    '1. Add Student',
    '2. View Students',
    '3. Search Student',
    '4. Update Student',
    '5. Delete Student',
    '6. Exit',
  ];

  while (true) {
    stdout.writeln('\n${'-' * 30}');
    for (final item in menu) {
      stdout.writeln(item);
    }
    stdout.writeln('-' * 30);

    final choice = _readNonEmptyString('Choose an option: ');

    switch (choice) {
      case '1':
        _handleAddStudent(manager);
        break;
      case '2':
        _handleViewStudents(manager);
        break;
      case '3':
        _handleSearchStudent(manager);
        break;
      case '4':
        _handleUpdateStudent(manager);
        break;
      case '5':
        _handleDeleteStudent(manager);
        break;
      case '6':
        stdout.writeln('Goodbye!');
        exit(0);
      default:
        stdout.writeln('Invalid option. Please choose from 1 to 6.');
    }
  }
}

void _handleAddStudent(StudentManager manager) {
  final id = _readInt('Enter student ID: ');
  final name = _readNonEmptyString('Enter student name: ');
  final age = _readInt('Enter student age: ');
  final grade = _readNonEmptyString('Enter student grade: ');

  final success = manager.addStudent(id: id, name: name, age: age, grade: grade);
  if (success) {
    stdout.writeln('Student added successfully.');
  } else {
    stdout.writeln('Unable to add student. Check ID, age, or empty fields.');
  }
}

void _handleViewStudents(StudentManager manager) {
  final students = manager.getAllStudents();
  if (students.isEmpty) {
    stdout.writeln('No student records found.');
    return;
  }

  stdout.writeln('\nStudent Records:');
  for (final student in students) {
    stdout.writeln(student);
  }
}

void _handleSearchStudent(StudentManager manager) {
  final query = _readNonEmptyString('Enter student name or ID to search: ');
  final results = manager.searchStudent(query);

  if (results.isEmpty) {
    stdout.writeln('No matching student found.');
  } else {
    stdout.writeln('\nSearch Results:');
    for (final student in results) {
      stdout.writeln(student);
    }
  }
}

void _handleUpdateStudent(StudentManager manager) {
  final id = _readInt('Enter student ID to update: ');
  final name = _readOptionalString('Enter new name (press Enter to keep current): ');
  final age = _readOptionalInt('Enter new age (press Enter to keep current): ');
  final grade = _readOptionalString('Enter new grade (press Enter to keep current): ');

  final success = manager.updateStudent(
    id,
    name: name,
    age: age,
    grade: grade,
  );

  if (success) {
    stdout.writeln('Student updated successfully.');
  } else {
    stdout.writeln('Student not found or invalid update details.');
  }
}

void _handleDeleteStudent(StudentManager manager) {
  final id = _readInt('Enter student ID to delete: ');
  final success = manager.deleteStudent(id);

  if (success) {
    stdout.writeln('Student deleted successfully.');
  } else {
    stdout.writeln('Student not found.');
  }
}

String _readNonEmptyString(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null) {
      stdout.writeln('Input was cancelled.');
      exit(0);
    }

    final trimmed = input.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }

    stdout.writeln('Value cannot be empty.');
  }
}

String? _readOptionalString(String prompt) {
  stdout.write(prompt);
  final input = stdin.readLineSync();
  if (input == null) {
    stdout.writeln('Input was cancelled.');
    exit(0);
  }

  final trimmed = input.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int _readInt(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null) {
      stdout.writeln('Input was cancelled.');
      exit(0);
    }

    final value = int.tryParse(input.trim());
    if (value != null) {
      return value;
    }

    stdout.writeln('Please enter a valid number.');
  }
}

int? _readOptionalInt(String prompt) {
  stdout.write(prompt);
  final input = stdin.readLineSync();
  if (input == null) {
    stdout.writeln('Input was cancelled.');
    exit(0);
  }

  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final value = int.tryParse(trimmed);
  if (value != null) {
    return value;
  }

  stdout.writeln('Please enter a valid number.');
  return _readOptionalInt(prompt);
}
