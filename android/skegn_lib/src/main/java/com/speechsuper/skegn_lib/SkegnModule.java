package com.speechsuper.skegn_lib;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.util.Log;
import android.widget.Toast;

import com.facebook.react.bridge.NativeModule;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.Callback;
import com.speechsuper.SkEgn;
import com.speechsuper.skegn_lib.SkegnManager;
import com.facebook.react.modules.core.DeviceEventManagerModule;
import com.facebook.react.bridge.Promise;


import com.facebook.react.bridge.ReadableMap;
import com.speechsuper.util.AiUtil;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.BufferedInputStream;
import java.io.FileInputStream;
import java.io.InputStream;
import java.util.List;
import java.util.UUID;

public class SkegnModule extends ReactContextBaseJavaModule {
    ReactApplicationContext context;
    private DeviceEventManagerModule.RCTDeviceEventEmitter eventEmitter;
    private static final String speechsuperAppKey = "Insert your appKey";
    private static final String speechsuperSecretKey = "Insert your SecretKey";

    public SkegnModule(ReactApplicationContext reactContext) {
        super(reactContext);
        this.context = reactContext;
    }

    @Override
    public String getName() {
        return "RNSkegn";
    }



    @ReactMethodreactNativeDemo.zip
    public void skegnNewWithAppKey(String appKey, String secretKey, final Callback callback) {
        Integer ret = SkegnManager.getInstance(this.context).initEngine(appKey, secretKey);
        if (ret == 1) {
            callback.invoke("1");
        } else {
            callback.invoke("0");
        }
    }


    @ReactMethod
    public void skegnNew(String engineType, String userId, final Callback callback) {
        Log.e("SpeechSuper", "init");
        Integer ret = SkegnManager.getInstance(this.context).initEngine(speechsuperAppKey, speechsuperSecretKey);
        Log.e("SpeechSuper", "initEngine ret is" + ret);

        if (ret == 1) {
            callback.invoke("1");
        } else {
            callback.invoke("0");
        }
    }
    SkegnManager.CallbackResult callbackResult = new SkegnManager.CallbackResult() {
        @Override
        public void run(final String result) {
            context.runOnUiQueueThread(new Runnable() {
                @Override
                public void run() {
                    if (context.hasActiveCatalystInstance()) {
                        try {
                            context.getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter.class)
                                    .emit("onScore", result);
                        } catch (Exception e) {
                            Log.e("SpeechSuper", "Error emitting event: " + e.getMessage());
                        }
                    } else {
                        Log.e("SpeechSuper", "React instance not ready yet. Dropping event.");
                    }
                }
            });
        }
    };

    @ReactMethod
    public void skegnStart(ReadableMap params) {
        Log.e("SpeechSuper", "skegnStart");
        String coreType = params.hasKey("coreType") ? params.getString("coreType") : "";
        String refText = params.hasKey("refText") ? params.getString("refText") : "";
        try {
            // 2. Create the JSON object inside the try block
            JSONObject requestObj = new JSONObject();
            requestObj.put("coreType", coreType);
            requestObj.put("refText", refText);

            // 3. Call the engine
            Integer ret = SkegnManager.getInstance(this.context).startSkegn(requestObj, callbackResult);

            if(ret == -1) {
                Log.e("SpeechSuper", "skegnStart error===>" + ret);
            }

        } catch (JSONException e) {
            // 4. Handle potential JSON errors here
            Log.e("SpeechSuper", "JSON construction failed: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @ReactMethod
    public void skegnStop() {
        SkegnManager.getInstance(this.context).stopSkegn(); //Stop evaluation.
    }

    @ReactMethod
    public void skegnDelete() {
        SkegnManager.getInstance(this.context).deleteSkegn();
    }

    @ReactMethod
    public void skegnCancel() {
        SkegnManager.getInstance(this.context).cancelSkegn();
    }

    @ReactMethod
    public void skegnPlayBack() {
        SkegnManager.getInstance(this.context).replay();
    }



    @ReactMethod
    public void checkInstall(String pkgName, final Promise promise){
        PackageManager manager = this.context.getPackageManager();
        List<PackageInfo> pkgList = manager.getInstalledPackages(0);
        for (int i = 0; i < pkgList.size(); i++) {
            PackageInfo pI = pkgList.get(i);
            if (pI.packageName.equalsIgnoreCase(pkgName)){
                promise.resolve(true);
                return;
            }

        }
        promise.resolve(false);
    }
}
