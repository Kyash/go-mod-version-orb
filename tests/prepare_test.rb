require "json"
require "open3"
require "tmpdir"
require "yaml"

orb = YAML.safe_load_file(File.expand_path("../orb.yml", __dir__))
prepare_step = orb.fetch("jobs").fetch("prepare").fetch("steps").find do |step|
  step.is_a?(Hash) && step.key?("run")
end
command = prepare_step.fetch("run").fetch("command")

cases = {
  "prefers the toolchain version" => ["go 1.25.0\ntoolchain go1.25.3\n", "1.25.3"],
  "uses the go version without a toolchain" => ["go 1.25.0\n", "1.25.0"],
  "uses the go version with the default toolchain" => ["go 1.25.0\ntoolchain default\n", "1.25.0"],
  "reports a missing version" => ["", nil],
}

cases.each do |name, (directives, expected_version)|
  Dir.mktmpdir do |directory|
    File.write(File.join(directory, "go.mod"), "module example.com/orb-test\n\n#{directives}")
    parameters_file = "pipeline-parameters.json"
    _, stderr, status = Open3.capture3(
      { "GOTOOLCHAIN" => "local" },
      "bash", "-eo", "pipefail", "-c",
      command.sub("/tmp/pipeline-parameters.json", parameters_file),
      chdir: directory,
    )

    if expected_version
      raise "#{name}: prepare failed: #{stderr}" unless status.success?

      parameters = JSON.parse(File.read(File.join(directory, parameters_file)))
      expected_parameters = { "go-version" => expected_version }
      raise "#{name}: expected #{expected_parameters}, got #{parameters}" unless parameters == expected_parameters
    else
      expected_error = "Go version could not be determined from go.mod"
      unless status.exitstatus == 1 && stderr.strip == expected_error
        raise "#{name}: expected exit 1 and #{expected_error.inspect}, got #{status.exitstatus} and #{stderr.inspect}"
      end
    end

    puts "PASS: #{name}"
  end
end
