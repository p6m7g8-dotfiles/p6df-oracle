# shellcheck shell=bash
######################################################################
#<
#
# Function: p6df::modules::oracle::cli::docker::build()
#
#>
######################################################################
p6df::modules::oracle::cli::docker::build() {

  ./buildDockerImage.sh -x -v 18.4.0

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::oracle::cli::docker::run()
#
#  Environment:	 ORACLE_PWD
#>
######################################################################
p6df::modules::oracle::cli::docker::run() {

  if [ -z "${ORACLE_PWD:-}" ]; then
    p6_error "ORACLE_PWD is empty: export ORACLE_PWD before running the oracle container"
    return 1
  fi
  export ORACLE_PWD

  local now_eps=$(p6_date_point_now_epoch_seconds)

  docker run -d --name "oracle-${now_eps}" -e 'ACCEPT_EULA=Y' -e ORACLE_PWD -p 11521:11521 oracle/database:18.4.0-xe

  p6_return_void
}
