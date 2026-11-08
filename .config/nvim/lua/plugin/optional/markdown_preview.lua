return {
  'selimacerbas/markdown-preview.nvim',
  dependencies = {
    'selimacerbas/live-server.nvim',
  },
  cmd = 'MarkdownPreview',
  main = 'mdkite',
  opts = {
    -- "takeover" (one tab) or "multi" (tab per instance)
    instance_mode = 'takeover',
  },
}
