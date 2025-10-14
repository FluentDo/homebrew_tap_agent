#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

NEW_VERSION=${NEW_VERSION:-$1}
if [ -z "$NEW_VERSION" ]; then
	echo "Usage: $0 <new_version> [release_url]"
	exit 1
fi

# Remove v prefix from version if present
NEW_VERSION=${NEW_VERSION#v}

FORMULA_FILE=${FORMULA_FILE:-"$REPO_ROOT/fluentdo-agent.rb"}
RELEASE_URL=${RELEASE_URL:-https://github.com/FluentDo/agent/releases/download/v$NEW_VERSION}

echo "Updating to version: $NEW_VERSION"
echo "Release URL: $RELEASE_URL"

# Get checksums
if ! curl -sSfLO "${RELEASE_URL}/sha256checksums.txt" ; then
	echo "Error: Could not download sha256checksums.txt from ${RELEASE_URL}"
	exit 1
fi

SHA256_AMD64=$(grep 'agent_darwin_amd64' sha256checksums.txt | awk '{print $1}')
SHA256_ARM64=$(grep 'agent_darwin_arm64' sha256checksums.txt | awk '{print $1}')
echo "sha256_amd64=$SHA256_AMD64"
echo "sha256_arm64=$SHA256_ARM64"

if [ -z "$SHA256_AMD64" ] || [ -z "$SHA256_ARM64" ]; then
	echo "Error: Could not find checksums for both architectures."
	exit 1
fi

# Check the release tarballs exist
for ARCH in amd64 arm64; do
	URL="${RELEASE_URL}/agent_darwin_${ARCH}.tar.gz"
	echo "Checking URL: $URL"
	if ! curl -sSfI "$URL" >/dev/null; then
		echo "Error: Release tarball not found at $URL"
		exit 1
	fi
done
echo "All release tarballs found."

# Update the formula file
cat <<EOF > "$FORMULA_FILE"
class FluentDo-Agent < Formula
	desc "FluentDo Agent - Enterprise hardened version of Fluent Bit."
	homepage "https://docs.fluent.do"
	version "$NEW_VERSION"
	license "Apache-2.0"

	on_macos do
		on_intel do
			if Hardware::CPU.is_64_bit?
				url "${RELEASE_URL}/agent_darwin_amd64.tar.gz"
				sha256 "$SHA256_AMD64"
				def install
					bin.install "agent_darwin_amd64" => "fluentdo-agent"
				end
			else
				raise "Unsupported CPU architecture"
			end
		end
		on_apple do
			if Hardware::CPU.is_64_bit?
				url "${RELEASE_URL}/agent_darwin_arm64.tar.gz"
				sha256 "$SHA256_ARM64"
				def install
					bin.install "agent_darwin_arm64" => "fluentdo-agent"
				end
			else
				raise "Unsupported CPU architecture"
			end
		end
	end

	test do
		system "#{bin}/fluentdo-agent --version"
	end
end
EOF