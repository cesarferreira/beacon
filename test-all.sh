#!/bin/bash

# Test runner for Beacon monorepo
# This is a simple wrapper around Melos for convenience
# You can also run 'melos run test:parallel' directly

set -e  # Exit on error

echo "🧪 Running Beacon Tests with Melos..."
echo ""

# Check if Melos is installed
if ! command -v melos &> /dev/null; then
    echo "❌ Melos is not installed. Please install it first:"
    echo "   dart pub global activate melos"
    exit 1
fi

# Bootstrap if needed (checks if .melos_tool exists)
if [ ! -d ".melos_tool" ]; then
    echo "🔧 Bootstrapping packages..."
    melos bootstrap
    echo ""
fi

# Run tests in parallel
melos run test:parallel

echo ""
echo "✨ All tests passed!"

