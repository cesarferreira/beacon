#!/bin/bash

# Test runner for Beacon monorepo
# This script runs tests for all packages in the project

set -e  # Exit on error

echo "🧪 Running Beacon Tests..."
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Test core package
echo -e "${BLUE}Testing core package...${NC}"
cd core
flutter test
CORE_EXIT=$?
cd ..

if [ $CORE_EXIT -eq 0 ]; then
    echo -e "${GREEN}✅ Core tests passed!${NC}"
    echo ""
else
    echo -e "${RED}❌ Core tests failed!${NC}"
    exit 1
fi

# Future: Add integration package tests here when they exist
# echo -e "${BLUE}Testing beacon_mixpanel...${NC}"
# cd integrations/beacon_mixpanel
# flutter test
# cd ../..

echo ""
echo -e "${GREEN}✨ All tests passed!${NC}"

