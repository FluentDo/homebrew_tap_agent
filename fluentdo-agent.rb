class FluentDo-Agent < Formula
	desc "FluentDo Agent - Enterprise hardened version of Fluent Bit."
	homepage "https://docs.fluent.do"
	version "1.2.3"
	license "Apache-2.0"

	on_macos do
		on_intel do
			if Hardware::CPU.is_64_bit?
				url "http://doesnotexist.com/agent_darwin_amd64.tar.gz"
				sha256 "1234567890"
				def install
					bin.install "agent_darwin_amd64" => "fluentdo-agent"
				end
			else
				raise "Unsupported CPU architecture"
			end
		end
		on_apple do
			if Hardware::CPU.is_64_bit?
				url "http://doesnotexist.com/agent_darwin_arm64.tar.gz"
				sha256 "1234567890"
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
