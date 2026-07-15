#!/bin/bash
# FilmMosaic E2E Integration Test Runner
#
# Prerequisites:
#   1. Backend running on localhost:3000
#   2. PostgreSQL running on port 5433
#   3. Flutter SDK installed
#   4. Android emulator running (or device connected)
#
# Usage:
#   ./run_tests.sh              # Run all tests
#   ./run_tests.sh auth         # Run only auth tests
#   ./run_tests.sh home         # Run only home tests
#   ./run_tests.sh search       # Run only search tests
#   ./run_tests.sh movie        # Run only movie tests
#   ./run_tests.sh review       # Run only review tests
#   ./run_tests.sh profile      # Run only profile tests
#   ./run_tests.sh follow       # Run only follow tests
#   ./run_tests.sh watchlist    # Run only watchlist tests
#   ./run_tests.sh recommendation  # Run only recommendation tests
#   ./run_tests.sh admin        # Run only admin tests

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "========================================"
echo "  FilmMosaic E2E Integration Tests"
echo "========================================"
echo ""

# Check if backend is running
echo "Checking backend..."
if ! curl -s http://localhost:3000/ > /dev/null 2>&1; then
    echo "ERROR: Backend not running on localhost:3000"
    echo "Start the backend first: cd ../backend && npm start"
    exit 1
fi
echo "Backend: OK"
echo ""

# Check if emulator is running
echo "Checking Flutter devices..."
flutter devices 2>/dev/null | head -5
echo ""

# Determine which tests to run
TEST_FILTER=""
if [ -n "$1" ]; then
    case "$1" in
        auth)           TEST_FILTER="auth_test.dart" ;;
        home)           TEST_FILTER="home_test.dart" ;;
        search)         TEST_FILTER="search_test.dart" ;;
        movie)          TEST_FILTER="movie_test.dart" ;;
        review)         TEST_FILTER="review_test.dart" ;;
        profile)        TEST_FILTER="profile_test.dart" ;;
        follow)         TEST_FILTER="follow_test.dart" ;;
        watchlist)      TEST_FILTER="watchlist_test.dart" ;;
        recommendation) TEST_FILTER="recommendation_test.dart" ;;
        admin)          TEST_FILTER="admin_test.dart" ;;
        *)
            echo "Unknown test: $1"
            echo "Available: auth, home, search, movie, review, profile, follow, watchlist, recommendation, admin"
            exit 1
            ;;
    esac
    echo "Running: $TEST_FILTER"
else
    echo "Running: ALL tests"
fi
echo ""

# Run the tests
cd "$PROJECT_DIR"

if [ -n "$TEST_FILTER" ]; then
    flutter test "integration_test/$TEST_FILTER" \
        --dart-define=API_BASE_URL=http://10.0.2.2:3000/api \
        -d emulator-5554 \
        --timeout 120s
else
    flutter test integration_test/ \
        --dart-define=API_BASE_URL=http://10.0.2.2:3000/api \
        -d emulator-5554 \
        --timeout 120s
fi

echo ""
echo "========================================"
echo "  Tests Complete"
echo "========================================"
