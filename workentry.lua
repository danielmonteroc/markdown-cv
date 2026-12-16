function Div(div)
  local is_work_entry = false
  for _, class in ipairs(div.classes) do
    if class == "workentry" then
      is_work_entry = true
      break
    end
  end

  if not is_work_entry then
    return nil
  end

  return {
    pandoc.RawBlock("latex", "\\Needspace{18\\baselineskip}"),
    pandoc.RawBlock("latex", "\\begin{samepage}"),
    div,
    pandoc.RawBlock("latex", "\\end{samepage}")
  }
end
