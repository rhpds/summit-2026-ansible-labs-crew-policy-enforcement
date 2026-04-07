# =============================================================================
# Maintenance window — package aap.maintenance
# =============================================================================
#
# Controller: set opa_query_path to  aap/maintenance
#
# Behaviour:
#   • Inside the time window: ONLY jobs with the maintenance label may run.
#   • Outside the window: jobs with the maintenance label may NOT run (they belong in
#     the window only). Jobs without the label may run as usual.
#
# The controller sets input.created (RFC3339) when the job is created — effectively
# “now” at launch for this check.
# =============================================================================

package aap.maintenance

# =============================================================================
# EDIT THIS SECTION FOR THE LAB
# =============================================================================

# Label name on the job template (must match exactly — controller sends input.labels[].name)
maintenance_label := "maintenance"

# IANA timezone for the window (examples: "UTC", "America/New_York", "Europe/Berlin")
timezone := "UTC"

# Window is [start, end) — includes start, excludes end (02:00–04:00 means 02:00 up to 03:59:59).
# Hours are 24-hour format (0–23): 2 = 2am, 14 = 2pm.
window_start_hour := 2
window_start_minute := 0
window_end_hour := 4
window_end_minute := 0

# =============================================================================
# Policy logic
# =============================================================================

has_maintenance_label {
	some i
	input.labels[i].name == maintenance_label
}

minutes_since_midnight := m {
	ns := time.parse_rfc3339_ns(input.created)
	clock := time.clock([ns, timezone])
	m := (clock[0] * 60) + clock[1]
}

window_start_minutes := (window_start_hour * 60) + window_start_minute

window_end_minutes := (window_end_hour * 60) + window_end_minute

in_window {
	minutes_since_midnight >= window_start_minutes
	minutes_since_midnight < window_end_minutes
}

# Inside window but not a maintenance job → deny
violation_msg[msg] {
	in_window
	not has_maintenance_label
	msg := sprintf(
		"Between %02d:%02d and %02d:%02d (%s) only jobs with label %q may run.",
		[window_start_hour, window_start_minute, window_end_hour, window_end_minute, timezone, maintenance_label],
	)
}

# Outside window but maintenance job → deny
violation_msg[msg] {
	not in_window
	has_maintenance_label
	msg := sprintf(
		"Jobs with label %q may only run between %02d:%02d and %02d:%02d (%s).",
		[maintenance_label, window_start_hour, window_start_minute, window_end_hour, window_end_minute, timezone],
	)
}

violations := [m | m := violation_msg[_]]

allowed := count(violations) == 0
