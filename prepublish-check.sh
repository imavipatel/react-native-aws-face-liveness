
#!/bin/bash

set -e

PACKAGE="@imavipatel/react-native-aws-face-liveness"

echo "======================================"
echo "   NPM PRE-PUBLISH VALIDATION"
echo "======================================"

echo ""
echo "1. Checking npm authentication..."
npm whoami

echo ""
echo "2. Checking package metadata..."
npm pkg get name version main types

echo ""
echo "3. Checking Git working tree..."
git status --short

echo ""
echo "4. Checking TypeScript..."
yarn typecheck

echo ""
echo "5. Checking ESLint..."
yarn lint

echo ""
echo "6. Building package using Bob..."
yarn prepare

echo ""
echo "7. Checking generated files..."

test -f lib/module/index.js || {
  echo "ERROR: Missing compiled JavaScript"
  exit 1
}

test -f lib/typescript/src/index.d.ts || {
  echo "ERROR: Missing TypeScript declarations"
  exit 1
}

test -f README.md || {
  echo "ERROR: Missing README"
  exit 1
}

test -f LICENSE || {
  echo "ERROR: Missing LICENSE"
  exit 1
}

echo "Generated files verified."

echo ""
echo "8. Checking native source files..."

test -d android/src/main || {
  echo "ERROR: Android source missing"
  exit 1
}

test -d ios || {
  echo "ERROR: iOS source missing"
  exit 1
}

echo "Native source files verified."

echo ""
echo "9. Checking npm package archive..."

npm pack --dry-run

echo ""
echo "10. Checking package name..."

ACTUAL_NAME=$(npm pkg get name | tr -d '"')

if [ "$ACTUAL_NAME" != "$PACKAGE" ]; then
  echo "ERROR: Incorrect package name: $ACTUAL_NAME"
  exit 1
fi

echo ""
echo "======================================"
echo " ALL PRE-PUBLISH CHECKS PASSED"
echo "======================================"
echo ""
echo "You can now review the package and publish."
