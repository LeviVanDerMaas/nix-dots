{ ... }:

{
  programs.claude-code = {
    enable = true;

    mutableSettings = true; # Settings are merged into files upon rebuild, not symlinked.
    settings = {
      theme = "auto";

      attribution = false; # Disables all forms attribution

      autoCompactEnabled = true; # Compact windows automatically when the compaction window is hit
      idleCompaction = true; # Create a compaction when the conversation cache expires
      precomputeCompactionEnabled = false; # Do not precompute compactions for autocompact

      promptSuggestionEnabled = false; # Don't suggest a prompt
      spinnerTipsEnabled = false; # Don't give tips under the spinner while working.
      awaySummaryEnabled = false; # Don't auto-recap in the background (/recap still works)
      workflowKeywordTriggerEnabled = false; # "Ultracode" being in a prompt doesn't trigger ultracode mode.
      feedbackSurveyRate = 0; # Never ask "How is claude doing this session?"
      env.CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = 1; # Neverer ask "How is claude doing this session"

      inputNeededNotifEnabled = true; # Remote sessions send phone push notifications when action is needed
      agentPushNotifEnabled = true; # Remote sessions send push notifications to phone when claude thinks it needs to.
    };
  };
}
