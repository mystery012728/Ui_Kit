package com.uikit.ui_kit_android

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.Mockito
import kotlin.test.Test

internal class UiKitAndroidPluginTest {
    @Test
    fun onMethodCall_isAvailable_returnsTrue() {
        val plugin = UiKitAndroidPlugin()
        val call = MethodCall("isAvailable", null)
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)
        Mockito.verify(mockResult).success(true)
    }
}
