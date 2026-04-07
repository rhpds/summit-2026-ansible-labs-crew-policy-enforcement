# =============================================================================
# Single-file lab policy — one package: aap.policies
# =============================================================================
#
# AAP Controller: set opa_query_path to  aap/policies
#
# OPA returns a document at data.aap.policies. The controller only requires:
#   allowed, violations
# Other rules below (allowed_keys, ok_*) also appear when you query OPA locally; that is
# normal and does not bother the controller.
# =============================================================================

package aap.extravars

# =============================================================================
# EDIT THIS SECTION FOR THE LAB (allow-lists)
# =============================================================================

allowed_keys := {
	"environment",
	"color",
}

ok_environment := {"dev", "prod"}

ok_color := {"blue", "green"}

# =============================================================================
# Policy logic (usually leave as-is)
# =============================================================================

violations := array.concat(
	array.concat(
		[sprintf("Key %q is not allowed. Add it to allowed_keys if it should be permitted.", [k]) |
			some k
			ev := object.get(input, "extra_vars", {})
			ev[k]
			not allowed_keys[k]
		],
		[sprintf("For key \"environment\", use one of %v — you sent %v.", [ok_environment, v]) |
			ev := object.get(input, "extra_vars", {})
			ev["environment"]
			v := ev["environment"]
			not ok_environment[v]
		],
	),
	[sprintf("For key \"color\", use one of %v — you sent %v.", [ok_color, v]) |
		ev := object.get(input, "extra_vars", {})
		ev["color"]
		v := ev["color"]
		not ok_color[v]
	],
)

allowed := count(violations) == 0