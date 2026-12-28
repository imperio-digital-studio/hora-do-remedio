package m.co.rh.id.a_medic_log.app.ui.page;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.net.Uri;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageView;

import m.co.rh.id.a_medic_log.R;
import m.co.rh.id.a_medic_log.app.util.DoacaoQr;
import m.co.rh.id.alogger.ILogger;
import m.co.rh.id.anavigator.StatefulView;
import m.co.rh.id.anavigator.annotation.NavInject;
import m.co.rh.id.aprovider.Provider;

/**
 * Área fixa de doação da Império Digital: botão + QR Code da campanha
 * única, sem travar nenhuma função do app.
 */
public class DonationsPage extends StatefulView<Activity> implements View.OnClickListener {
    private static final String TAG = DonationsPage.class.getName();

    @NavInject
    private transient Provider mProvider;

    @Override
    protected View createView(Activity activity, ViewGroup container) {
        View rootLayout = activity.getLayoutInflater().inflate(R.layout.page_donations, container, false);
        Button donate = rootLayout.findViewById(R.id.button_donate);
        donate.setOnClickListener(this);
        ImageView qr = rootLayout.findViewById(R.id.image_qr_doacao);
        Bitmap bitmap = DoacaoQr.gerar(640);
        if (bitmap != null) {
            qr.setImageBitmap(bitmap);
        }
        return rootLayout;
    }

    @Override
    public void onClick(View view) {
        if (view.getId() == R.id.button_donate) {
            Context context = view.getContext();
            Intent webIntent = new Intent(Intent.ACTION_VIEW, Uri.parse(DoacaoQr.URL_DOACAO));
            try {
                context.startActivity(webIntent);
            } catch (ActivityNotFoundException e) {
                mProvider.get(ILogger.class)
                        .i(TAG, context.getString(R.string.error_no_app_to_open_link));
            }
            mProvider.get(ILogger.class)
                    .i(TAG, context.getString(R.string.donation_thank_you));
        }
    }
}
