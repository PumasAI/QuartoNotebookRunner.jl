import TestItemRunner

# Python for the PythonCall tests. `CondaPkg.add` writes to the temporary test
# environment only, and must run before PythonCall loads. Renovate bumps both.
# renovate: datasource=conda depName=conda-forge/python
const PYTHON_VERSION = "3.15.3"
# Julia < 1.10 can't use the CondaPkg and PythonCall releases that support
# conda-forge's current Python builds, so it stays on Python 3.12.
# renovate: datasource=conda depName=conda-forge/python
const PYTHON_VERSION_JULIA_1_6 = "3.12.16"
import CondaPkg
CondaPkg.add(
    "python";
    version = "==" * (VERSION < v"1.10" ? PYTHON_VERSION_JULIA_1_6 : PYTHON_VERSION),
    resolve = false,
)

# Some test dependencies (e.g., Plots/GR) require newer Julia versions and
# won't compile on older ones. Tag such tests with :juliaXY (e.g., :julia110)
# and add the minimum version here. The filter skips tests whose required
# version exceeds the current Julia version.
#
# Some packages are conditionally removed by CI on certain platforms (e.g.,
# RCall on Windows + Julia 1.12+ due to temp cleanup hangs). Tests tagged
# with the package name are skipped when the package isn't available.
const RCALL_AVAILABLE = !isnothing(Base.find_package("RCall"))

function should_run(ti)
    version_tags = (julia110 = v"1.10", julia112 = v"1.12")
    for tag in ti.tags
        min_ver = get(version_tags, tag, nothing)
        min_ver !== nothing && VERSION < min_ver && return false
    end
    if :rcall in ti.tags && !RCALL_AVAILABLE
        return false
    end
    return true
end

TestItemRunner.@run_package_tests filter = should_run
