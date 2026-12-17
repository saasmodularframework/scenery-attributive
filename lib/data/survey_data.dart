class SurveyItem {
  final String id, question, normative;
  final List<String> options;
  const SurveyItem(this.id, this.question, this.options, this.normative);
}

class QuestionnaireItem {
  final String id, question, rubric, modelAnswer;

  final List<String> distractors;
  const QuestionnaireItem(this.id, this.question, this.rubric, this.modelAnswer, this.distractors);

  List<String> get steps => modelAnswer.split(';').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  List<String> get options {
    final out = <String>[];
    final a = steps;
    for (var i = 0; i < a.length || i < distractors.length; i++) {
      if (i < a.length) out.add(a[i]);
      if (i < distractors.length) out.add(distractors[i]);
    }
    return out;
  }

  List<String> get dimensions => rubric.split('→').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
}

const surveyItems = <SurveyItem>[
  SurveyItem('S1', 'How should schema changes be versioned and applied in a team?',
      ['Manual scripts', 'Versioned migration tool', 'ORM auto-migrate', 'DBA-managed', 'None'], 'Versioned migration tool'),
  SurveyItem('S2', 'How should SQL injection be prevented in dynamic queries?',
      ['Always parameterized', 'ORM only', 'Manual escaping', 'Code review only', 'Not enforced'], 'Always parameterized'),
  SurveyItem('S3', 'How should indexes be chosen for a table with known query patterns?',
      ['Guess', 'Query analysis + measurement', 'DBA decides', 'Never add', 'Other'], 'Query analysis + measurement'),
  SurveyItem('S4', 'How should data integrity be enforced in a relational schema?',
      ['Always (FK, NOT NULL, CHECK, UNIQUE)', 'App-layer only', 'Mixed by case', 'Rarely', 'Never'], 'Always (FK, NOT NULL, CHECK, UNIQUE)'),
  SurveyItem('S5', 'How should transaction isolation be chosen for a workload?',
      ['Default only', 'Match anomaly risk to isolation level', 'Always SERIALIZABLE', 'Always READ COMMITTED', 'No standard'],
      'Match anomaly risk to isolation level'),
  SurveyItem('S6', 'How should a senior developer respond to a review request on a SQL migration?',
      ['<1h', 'Same day', '1–2 days', 'When free', 'No standard'], 'Same day'),
  SurveyItem('S7', 'How should query performance regressions be caught before production?',
      ['CI benchmarks + plan checks', 'Manual review', 'Post-release', 'Not caught', 'Other'], 'CI benchmarks + plan checks'),
  SurveyItem('S8', 'How should deadlocks be handled in application code?',
      ['Retry with backoff + logging', 'Ignore', 'Fail fast', 'Manual intervention', 'Other'], 'Retry with backoff + logging'),
  SurveyItem('S9', 'How should large tables be managed for query performance?',
      ['Partitioning + archival strategy', 'Grow indefinitely', 'Reindex only', 'No strategy', 'Other'], 'Partitioning + archival strategy'),
  SurveyItem('S10', 'How should database backups be validated?',
      ['Regular restore tests', 'Backup only', 'Trust provider', 'Never', 'Other'], 'Regular restore tests'),
  SurveyItem('S11', 'How should read replicas be used?',
      ['Offload reads with staleness awareness', 'All reads', 'Writes too', 'Not used', 'Other'], 'Offload reads with staleness awareness'),
  SurveyItem('S12', 'How should ORM-generated SQL be reviewed?',
      ['Inspect generated SQL + plans', 'Trust ORM', 'Disable logging', 'Never', 'Other'], 'Inspect generated SQL + plans'),
  SurveyItem('S13', 'How should NULL semantics be handled in queries?',
      ['Explicit IS NULL / COALESCE', 'Implicit comparisons', 'Ignore', 'Other'], 'Explicit IS NULL / COALESCE'),
  SurveyItem('S14', 'How should stored procedures be treated in a codebase?',
      ['Versioned + tested like code', 'Ad hoc in DB', 'Avoid entirely', 'DBA-only', 'Other'], 'Versioned + tested like code'),
  SurveyItem('S15', 'How should pagination be implemented on large result sets?',
      ['Keyset pagination', 'OFFSET', 'Fetch all', 'Random', 'Other'], 'Keyset pagination'),
  SurveyItem('S16', 'How should collation and character sets be chosen?',
      ['Explicit per-column, UTF-8/UTF8MB4', 'Default', 'Per-server', 'Ignore', 'Other'], 'Explicit per-column, UTF-8/UTF8MB4'),
  SurveyItem('S17', 'How should slow query logs be used?',
      ['Reviewed regularly + triaged', 'Ignored', 'Enabled only in incidents', 'Never', 'Other'], 'Reviewed regularly + triaged'),
  SurveyItem('S18', 'How should database access be audited?',
      ['Least privilege + audit logging', 'Shared admin', 'No audit', 'Other'], 'Least privilege + audit logging'),
  SurveyItem('S19', 'How should schema denormalization be decided?',
      ['Measured read/write tradeoff + documented', 'Always normalize', 'Always denormalize', 'Gut feel', 'Other'],
      'Measured read/write tradeoff + documented'),
];

const questionnaireItems = <QuestionnaireItem>[
  QuestionnaireItem('Q1', 'Diagnose a query on a table with rows.', 'EXPLAIN/plan → indexes → stats → rewrite → partitioning',
      'Run EXPLAIN ANALYZE; inspect seq scans/missing indexes; check statistics; rewrite query; consider partitioning', ['Add random indexes until it feels faster', 'Restart the database server']),
  QuestionnaireItem('Q2', 'Normalize vs denormalize for high-read reporting?', 'Read/write tradeoff → materialized views → consistency',
      'Normalize for writes; denormalize/materialized views for reads; weigh consistency vs latency', ['Always denormalize every table', 'Skip measuring and keep one design forever']),
  QuestionnaireItem('Q3', 'Indexing strategy for a mixed read/write table.', 'Composite/covering → write overhead → cleanup',
      'Composite/covering indexes for hot queries; measure write overhead; drop unused indexes', ['Index every column', 'Never review index usage']),
  QuestionnaireItem('Q4', 'Design multi-tenant SaaS DB architecture.', 'Shared vs isolated → row-level security → sharding',
      'Shared schema + tenant_id + row-level security; isolate large tenants; plan sharding', ['One database per tenant with no automation', 'Filter tenants only in the UI']),
  QuestionnaireItem('Q5', 'Choose between ORM and raw SQL for a hot path.', 'Readability → performance → escape hatches',
      'ORM for CRUD; raw SQL for hot paths/reporting; measure and keep escape hatches', ['Always use raw SQL everywhere', 'Never look at generated SQL']),
  QuestionnaireItem('Q6', 'Design a zero-downtime schema migration.', 'Expand/contract → backfill → rollback',
      'Expand-contract pattern; dual-write/backfill; backward-compatible; rollback plan; monitor', ['Drop and recreate the table during business hours', 'Skip the rollback plan']),
  QuestionnaireItem('Q7', 'Enforce data integrity across services.', 'Constraints → transactions → idempotency → reconciliation',
      'DB constraints (FK/CHECK/UNIQUE); ACID transactions; idempotent writes; reconciliation jobs', ['Rely only on application-level checks', 'Disable constraints for speed']),
  QuestionnaireItem('Q8', 'Handle a data corruption incident.', 'Detect → contain → restore → root cause → prevent',
      'Detect via checks; contain writes; restore from backup/PITR; root-cause; add constraints/monitoring', ['Keep writing and hope it resolves', 'Delete the affected tables']),
  QuestionnaireItem('Q9', 'Prevent SQL injection in dynamic queries.', 'Parameterization → least privilege → input validation',
      'Parameterized queries always; least-privilege DB accounts; validate/sanitize inputs; never concatenate', ['Concatenate user input into queries', 'Run the app as the DB superuser']),
  QuestionnaireItem('Q10', 'Debug a deadlock in production.', 'Isolation levels → lock ordering → retries → monitoring',
      'Identify lock-order conflict; shrink transaction scope; set isolation level; retry with backoff; monitor DB logs', ['Kill random sessions', 'Raise isolation everywhere and ignore the logs']),
  QuestionnaireItem('Q11', 'Tune a query that regressed after a deploy.', 'Plan diff → stats → index change → rollback',
      'Compare plans before/after; check stats and new indexes; rollback or add index; add regression test', ['Ignore plans and add more hardware', 'Wait for users to report it']),
  QuestionnaireItem('Q12', 'Design partitioning for a time-series table.', 'Range partitioning → retention → query pruning',
      'Range partition by time; retention/drop partitions; ensure partition pruning in queries', ['Hash partition by a random key', 'Keep all rows forever in one partition']),
  QuestionnaireItem('Q13', 'Choose isolation level for a payment transaction.', 'Anomaly risk → isolation → locking → retries',
      'SERIALIZABLE or REPEATABLE READ as needed; short transactions; retry on serialization failure', ['Use READ UNCOMMITTED for speed', 'Hold locks while calling external services']),
  QuestionnaireItem('Q14', 'Handle a long-running migration on a live table.', 'Online DDL → batching → lock avoidance → monitoring',
      'Online DDL or batched backfill; avoid long locks; monitor replication lag; rollback plan', ['Run one huge transaction', 'Ignore replication lag']),
  QuestionnaireItem('Q15', 'Optimize a report query joining 6 tables.', 'Plan → join order → indexes → materialization',
      'Read plan; fix join order/indexes; consider materialized view; measure before/after', ['Join in application code row by row', 'Skip measuring before and after']),
  QuestionnaireItem('Q16', 'Resolve replication lag affecting reads.', 'Detect → cause → route → monitor',
      'Measure lag; identify cause (heavy writes/long queries); route reads or wait; monitor and alert', ['Route all reads to the lagging replica', 'Ignore alerts']),
  QuestionnaireItem('Q17', 'Design keyset pagination for a large table.', 'Cursor → index → stability → edge cases',
      'Cursor on indexed unique column; stable ordering; handle ties and deletes; avoid OFFSET', ['Use large OFFSET values', 'Order by a non-unique column only']),
  QuestionnaireItem('Q18', 'Audit and harden DB access.', 'Least privilege → roles → audit logs → rotation',
      'Role-based least privilege; audit logging; credential rotation; review grants periodically', ['Share one admin account', 'Never rotate credentials']),
  QuestionnaireItem('Q19', 'Lead a team through a DB incident.', 'Triage → communicate → mitigate → postmortem',
      'Triage severity; communicate status; mitigate first; blameless postmortem with action items', ['Skip communication until it is fixed', 'Assign blame in the postmortem']),
  QuestionnaireItem('Q20', 'Set SQL review standards for a team.', 'Checklist → CI checks → review → evolution',
      'Codify checklist (plans, indexes, migrations); enforce via CI; require peer review; evolve standards from incidents', ['Leave reviews to personal taste', 'Never revisit the standards']),
];
