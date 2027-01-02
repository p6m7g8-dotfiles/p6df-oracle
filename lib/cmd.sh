# shellcheck shell=bash
######################################################################
#<
#
# Function: p6df::modules::oracle::cmd::sql(...)
#
#  Args:
#	... -
#
#  Environment:	 ORACLE_PWD
#>
######################################################################
p6df::modules::oracle::cmd::sql() {
  shift 0

  if [ -z "${ORACLE_PWD:-}" ]; then
    p6_error "ORACLE_PWD is empty: export ORACLE_PWD before running sqlplus"
    return 1
  fi

  # the connect string form is kept so extra args (@script, -S) still work; it exposes the password in argv
  sqlplus "sys/${ORACLE_PWD}@//localhost:11521/XE" as sysdba "$@"

  p6_return_void
}
