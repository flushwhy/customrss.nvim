---@module 'luassert'

local Fetch = require("customrss.fetch")

describe("customrss.fetch", function()
  it("reports curl spawn failures without throwing", function()
    local original_system = vim.system
    local original_exepath = vim.fn.exepath
    local original_executable = vim.fn.executable

    vim.fn.exepath = function(_)
      return "/usr/bin/curl"
    end
    vim.fn.executable = function(_)
      return 1
    end
    vim.system = function()
      error("EFTYPE: inappropriate file type or format", 0)
    end

    local callback_ok, err
    local success, failure = pcall(function()
      Fetch._curl_get("https://example.com/feed.xml", 1000, function(result_ok, message)
        callback_ok = result_ok
        err = message
      end)
    end)

    vim.system = original_system
    vim.fn.exepath = original_exepath
    vim.fn.executable = original_executable

    assert.is_true(success)
    assert.is_false(callback_ok)
    assert.is_true(err ~= nil and err:find("failed to start curl", 1, true) ~= nil)
  end)

  it("rejects invalid feed URLs", function()
    local callback_ok, err
    Fetch._curl_get("", 1000, function(result_ok, message)
      callback_ok = result_ok
      err = message
    end)

    assert.is_false(callback_ok)
    assert.are.equal("invalid feed URL", err)
  end)
end)
