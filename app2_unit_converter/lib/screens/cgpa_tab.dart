import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../theme/app_theme.dart';
import '../utils/cgpa.dart';
import '../widgets/course_tile.dart';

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

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: AppTheme.chalk,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppTheme.ink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        elevation: 0,
        margin: const EdgeInsets.all(16),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
    );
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
    _showSnack('${course.title} added');
  }

  void _removeCourse(int index) {
    final removed = _courses[index];
    setState(() => _courses.removeAt(index));
    _showSnack('${removed.title} removed');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = Theme.of(context).colorScheme;
    final ruleColor = colors.onSurface;
    final labelStyle = TextStyle(
      color: ruleColor,
      fontSize: 12.5,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.1,
    );

    final courseCount = _courses.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(width: 10, height: 10, color: AppTheme.orange),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Quick CGPA',
                      style: TextStyle(
                        color: ruleColor,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _GpaSummaryCard(courses: _courses),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Add a course',
                          style: TextStyle(
                            color: ruleColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Container(height: 2, color: ruleColor)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Course title (optional)', style: labelStyle),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('courseTitleInput'),
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      style: TextStyle(
                        color: ruleColor,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: AppTheme.fieldDecoration(
                        context,
                        hint: 'e.g. CSC 307',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Credit units', style: labelStyle),
                              const SizedBox(height: 6),
                              TextFormField(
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
                                // after a successful add would otherwise show
                                // "Enter credit units" straight away.
                                validator: _validateCredits,
                                onFieldSubmitted: (_) => _addCourse(),
                                style: TextStyle(
                                  color: ruleColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                                decoration: AppTheme.fieldDecoration(
                                  context,
                                  hint: '3',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Grade', style: labelStyle),
                              const SizedBox(height: 6),
                              _GradeField(
                                value: _selectedGrade,
                                onChanged: (grade) {
                                  if (grade == null) return;
                                  setState(() => _selectedGrade = grade);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: colors.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Grade points: A=5, B=4, C=3, D=2, E=1, F=0',
                            style: TextStyle(
                              color: colors.onSurface.withValues(alpha: 0.58),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        key: const Key('addCourseButton'),
                        onPressed: _addCourse,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.blue,
                          foregroundColor: AppTheme.chalk,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Archivo',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.1,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Add course'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Courses',
                      style: TextStyle(
                        color: ruleColor,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  Container(
                    color: AppTheme.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      '$courseCount added',
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_courses.isEmpty)
                const _EmptyCourses()
              else
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: ruleColor, width: 2),
                      bottom: BorderSide(color: ruleColor, width: 2),
                    ),
                  ),
                  child: Column(
                    children: [
                      for (var index = 0; index < _courses.length; index++) ...[
                        if (index > 0)
                          Container(height: 1, color: colors.outlineVariant),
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

    return Container(
      width: double.infinity,
      color: AppTheme.ink,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, color: AppTheme.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'CGPA',
                  style: TextStyle(
                    color: AppTheme.chalk.withValues(alpha: 0.85),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.chalk.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: const Text(
                  '5.0 scale',
                  style: TextStyle(
                    color: AppTheme.chalk,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hasCourses ? gpa.toStringAsFixed(2) : '—',
                key: const Key('cgpaValue'),
                style: const TextStyle(
                  color: AppTheme.chalk,
                  fontSize: 58,
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                  letterSpacing: -2.2,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 9, bottom: 7),
                child: Text(
                  '/ 5.00',
                  style: TextStyle(
                    color: AppTheme.chalk.withValues(alpha: 0.62),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: AppTheme.chalk.withValues(alpha: 0.22)),
          const SizedBox(height: 10),
          if (hasCourses)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StatCell(
                    value: '$courseCount',
                    label: courseCount == 1 ? 'course' : 'courses',
                  ),
                ),
                const _StatRule(),
                Expanded(
                  child: _StatCell(value: '$units', label: 'total units'),
                ),
                const _StatRule(),
                Expanded(
                  child: _StatCell(
                    value: points.toStringAsFixed(1),
                    label: 'quality points',
                  ),
                ),
              ],
            )
          else
            Text(
              'Add a course below and your CGPA will appear here.',
              style: TextStyle(
                color: AppTheme.chalk.withValues(alpha: 0.72),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.chalk,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.1,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.chalk.withValues(alpha: 0.62),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _StatRule extends StatelessWidget {
  const _StatRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: AppTheme.chalk.withValues(alpha: 0.22),
    );
  }
}

class _GradeField extends StatelessWidget {
  const _GradeField({required this.value, required this.onChanged});

  final Grade value;
  final ValueChanged<Grade?> onChanged;

  @override
  Widget build(BuildContext context) {
    final ruleColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      height: 52,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.fieldFill,
        border: Border.all(color: ruleColor, width: 2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Grade>(
          key: const Key('gradeDropdown'),
          value: value,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.zero,
          dropdownColor: AppTheme.fieldFill,
          icon: Icon(Icons.expand_more_rounded, color: ruleColor),
          items: [
            for (final grade in Grade.values)
              DropdownMenuItem<Grade>(
                value: grade,
                child: Text(
                  '${grade.label}  ·  ${grade.points.toStringAsFixed(1)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Archivo',
                    color: AppTheme.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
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
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colors.onSurface, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No courses yet',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Add your first course above and your CGPA will appear.',
            style: TextStyle(
              color: colors.onSurface.withValues(alpha: 0.62),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
