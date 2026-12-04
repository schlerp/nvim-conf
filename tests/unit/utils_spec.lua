local utils = require("core.utils")

describe("core.utils", function()
    describe("try_import_module", function()
        it(
            "returns the module when it exists",
            function() assert.are.equal(utils, utils.try_import_module("core.utils")) end
        )

        it(
            "returns nil when the module does not exist",
            function() assert.is_nil(utils.try_import_module("does.not.exist")) end
        )
    end)

    describe("is_in_array", function()
        it("finds present values and rejects missing ones", function()
            assert.is_true(utils.is_in_array("b", { "a", "b" }))
            assert.is_false(utils.is_in_array("c", { "a", "b" }))
        end)
    end)

    describe("is_truthy", function()
        for _, value in ipairs({ "true", "TRUE", "1", "yes", "Y", "t" }) do
            it(
                "treats '" .. value .. "' as true",
                function() assert.is_true(utils.is_truthy(value)) end
            )
        end
        for _, value in ipairs({ "false", "0", "no", "", "nope" }) do
            it(
                "treats '" .. value .. "' as false",
                function() assert.is_false(utils.is_truthy(value)) end
            )
        end
    end)

    describe("get_env_bool", function()
        local name = "NVIM_CONF_TEST_FLAG"
        after_each(function() vim.env[name] = nil end)

        it("returns the default when unset", function()
            assert.is_false(utils.get_env_bool(name, false))
            assert.is_true(utils.get_env_bool(name, true))
        end)

        it("reads truthy and falsy values", function()
            vim.env[name] = "1"
            assert.is_true(utils.get_env_bool(name, false))
            vim.env[name] = "0"
            assert.is_false(utils.get_env_bool(name, true))
        end)
    end)
end)
