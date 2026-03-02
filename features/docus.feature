Feature: CLI Documentation Extraction
  As a developer or LLM assistant
  I want to generate comprehensive CLI documentation in a single invocation
  So that I can understand all commands without repeatedly running --help

  Background:
    Given docus.py is available in the Python path

  # ---------------------------------------------------------------------------
  # Output
  # ---------------------------------------------------------------------------

  Scenario: Document a command and write to a file
    Given the command "echo" is available
    When I run docus on "echo"
    Then a Markdown file "echo.md" is created
    And it contains a heading for "echo" and an Index section

  Scenario: Write to a custom output file
    Given the command "echo" is available
    When I run docus on "echo" with "--output /tmp/custom.md"
    Then the file "/tmp/custom.md" is created
    And "echo.md" is NOT created

  Scenario: Print to stdout
    Given the command "echo" is available
    When I run docus on "echo" with "--stdout"
    Then the Markdown is printed to standard output
    And no file is created

  # ---------------------------------------------------------------------------
  # Recursive exploration
  # ---------------------------------------------------------------------------

  Scenario: Recursively explore a command tree
    Given a command "mycli" with subcommands "init", "run", and "config"
    When I run docus on "mycli"
    Then the output contains a section for each of the four commands
    And the Index lists all of them

  Scenario: Explore nested subcommands
    Given "mycli config" has subcommands "get" and "set"
    When I run docus on "mycli"
    Then the output contains sections for "mycli config get" and "mycli config set"

  Scenario: Detect subcommands from different CLI formats
    Given a command whose help lists subcommands in any common format
    When I run docus on it
    Then all listed subcommands are discovered and documented

  # ---------------------------------------------------------------------------
  # Parallel execution
  # ---------------------------------------------------------------------------

  Scenario: Subcommands are explored concurrently
    Given a command with several subcommands each taking noticeable time to respond
    When I run docus on it
    Then the total time is significantly less than running each --help sequentially

  # ---------------------------------------------------------------------------
  # Deduplication
  # ---------------------------------------------------------------------------

  Scenario: Repeated paragraphs appear only once
    Given subcommands that share a common "Global Flags" paragraph
    When I run docus on the parent command
    Then the shared paragraph appears in full exactly once
    And subsequent occurrences are replaced with a reference to the first

  # ---------------------------------------------------------------------------
  # Depth limiting
  # ---------------------------------------------------------------------------

  Scenario: Respect --max-depth
    Given a command tree deeper than the requested limit
    When I run docus with "--max-depth 2"
    Then nodes within the limit are documented
    And nodes beyond the limit are not included

  # ---------------------------------------------------------------------------
  # Error handling
  # ---------------------------------------------------------------------------

  Scenario: Command not found
    Given a command that does not exist on the system
    When I run docus on it
    Then docus exits with a non-zero status code
    And an error message is printed to stderr

  Scenario: A subcommand produces no help output
    Given a subcommand that returns nothing for --help
    When I run docus on the parent
    Then the section for that subcommand notes no documentation is available

  # ---------------------------------------------------------------------------
  # Subcommand entry point
  # ---------------------------------------------------------------------------

  Scenario: Start exploration from a subcommand
    Given "mycli config" has subcommands "get" and "set"
    When I run docus on "mycli config"
    Then the document is rooted at "mycli config"
    And it contains sections for "mycli config get" and "mycli config set"
    And "mycli" itself does not appear as a top-level section

  Scenario: Default output filename reflects the full entry point
    When I run docus on "git commit"
    Then the default output file is named "git-commit.md"
