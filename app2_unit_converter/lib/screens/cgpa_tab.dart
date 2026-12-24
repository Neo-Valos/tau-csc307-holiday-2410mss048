import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../theme/app_theme.dart';
import '../utils/cgpa.dart';
import '../widgets/course_tile.dart';
import '../widgets/panel.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _creditsController = TextEditingController();
  final List<Course> _courses = [];

  Grade _selectedGrade = Grade.a;

  // Keeps the course list alive while the user visits the converter tab.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _titleController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  String? _validateCredits(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return 'Enter credit units';

    final units = int.tryParse(text);
    if (units == null) return 'Use a whole number';
    if (units <= 0) return 'Credit units must be greater than 0';
    if (units > 12) return 'Max 12 units per course';

    return null;
  }

  void _addCourse() {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final course = Course(
      title: _titleController.text,
      creditUnits: int.parse(_creditsController.text.trim()),
      grade: _selectedGrade,
    );

    setState(() {
      _courses.add(course);
      _selectedGrade = Grade.a;
    });

    _formKey.currentState?.reset();
    _titleController.clear();
    _creditsController.clear();

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${course.title} added'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeCourse(int index) {
    final removed = _courses[index];
    setState(() => _courses.removeAt(index));

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${removed.title} removed'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GpaSummaryCard(courses: _courses),
              const SizedBox(height: 16),
              Panel(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.school_outlined,
                              color: colors.primary,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Add a course',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Credit units and grade are all you need.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurface.withValues(
                                      alpha: 0.6,
                                    ),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        key: const Key('courseTitleInput'),
                        controller: _titleController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [LengthLimitingTextInputFormatter(60)],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: AppTheme.fieldDecoration(
                          context,
                          label: 'Course title (optional)',
                          hint: 'e.g. CSC 307',
                          icon: Icons.menu_book_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: const Key('creditsInput'),
                              controller: _creditsController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    signed: true,
                                  ),
                              textInputAction: TextInputAction.done,
                              // Keep minus signs and dots in the field so the
                              // validator can reject them with a clear message
                              // instead of silently turning "-3" into "3".
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.\-]'),
                                ),
                              ],
                              // Validate on submit only: clearing the field
                              // after a successful add would otherwise trigger
                              // "Enter credit units" straight away.
                              validator: _validateCredits,
                              onFieldSubmitted: (_) => _addCourse(),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: AppTheme.fieldDecoration(
                                context,
                                label: 'Credit units',
                                hint: '3',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GradeField(
                              value: _selectedGrade,
                              onChanged: (grade) {
                                if (grade == null) return;
                                setState(() => _selectedGrade = grade);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: colors.onSurface.withValues(alpha: 0.48),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Grade points: A=5, B=4, C=3, D=2, E=1, F=0',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.56),
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        key: const Key('addCourseButton'),
                        onPressed: _addCourse,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Add course'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Courses',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_courses.length} added',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_courses.isEmpty)
                      const _EmptyCourses()
                    else
                      for (var index = 0; index < _courses.length; index++) ...[
                        if (index > 0) Divider(height: 1),
                        CourseTile(
                          course: _courses[index],
                          onRemove: () => _removeCourse(index),
                        ),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GpaSummaryCard extends StatelessWidget {
  const _GpaSummaryCard({required this.courses});

  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    final hasCourses = courses.isNotEmpty;
    final gpa = calculateGpa(courses);
    final units = totalCreditUnits(courses);
    final points = totalQualityPoints(courses);
    final courseCount = courses.length;

    final summary = hasCourses
        ? '$courseCount ${courseCount == 1 ? 'course' : 'courses'}  •  '
              '$units total units  •  ${points.toStringAsFixed(1)} quality points'
        : 'Add a course below and your CGPA will update right here.';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16264C), Color(0xFF24417A), Color(0xFF355CA6)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D3567).withValues(alpha: 0.26),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -46,
            right: -32,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -58,
            left: -34,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_graph_rounded,
                      color: Color(0xFFFFB27A),
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'CUMULATIVE GPA',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.74),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: const Text(
                        '5.0 SCALE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      hasCourses ? gpa.toStringAsFixed(2) : '—',
                      key: const Key('cgpaValue'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 46,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        letterSpacing: -1.2,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 7, bottom: 6),
                      child: Text(
                        '/ 5.00',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.74),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeField extends StatelessWidget {
  const _GradeField({required this.value, required this.onChanged});

  final Grade value;
  final ValueChanged<Grade?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final roundedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Grade',
        filled: true,
        fillColor: const Color(0xFFF7F9FD),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        border: roundedBorder,
        enabledBorder: roundedBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 1.8),
        ),
        labelStyle: TextStyle(
          color: colors.onSurface.withValues(alpha: 0.62),
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
        floatingLabelStyle: TextStyle(
          color: colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Grade>(
          key: const Key('gradeDropdown'),
          value: value,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(16),
          icon: Icon(
            Icons.expand_more_rounded,
            color: colors.onSurface.withValues(alpha: 0.55),
          ),
          items: [
            for (final grade in Grade.values)
              DropdownMenuItem<Grade>(
                value: grade,
                child: Text(
                  '${grade.label}  ·  ${grade.points.toStringAsFixed(1)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _EmptyCourses extends StatelessWidget {
  const _EmptyCourses();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.library_add_outlined,
              color: colors.secondary,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No courses yet',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Add your first course above and your CGPA will appear.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
