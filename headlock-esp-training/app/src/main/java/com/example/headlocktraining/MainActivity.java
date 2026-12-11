package com.example.headlocktraining;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.*;
import android.view.*;
import android.widget.*;
import android.content.Context;

public class MainActivity extends Activity {
    private TrainingView trainingView;
    private boolean aimAssist = false;
    private boolean lines = true;

    @Override public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        LinearLayout page = new LinearLayout(this);
        page.setOrientation(LinearLayout.VERTICAL);
        page.setPadding(dp(18), dp(22), dp(18), dp(18));
        page.setBackgroundColor(Color.rgb(12, 14, 24));

        TextView title = new TextView(this);
        title.setText("HEADLOCK  •  TRAINING");
        title.setTextColor(Color.WHITE);
        title.setTextSize(22);
        title.setTypeface(null, 1);
        page.addView(title);

        TextView subtitle = new TextView(this);
        subtitle.setText("Simulador independente — não lê nem altera o Free Fire.");
        subtitle.setTextColor(Color.LTGRAY);
        subtitle.setTextSize(12);
        subtitle.setPadding(0, dp(6), 0, dp(16));
        page.addView(subtitle);

        Button aimButton = makeButton("AIM ASSIST: DESLIGADO");
        TextView aimStatus = status("Treino: mira manual");
        aimButton.setOnClickListener(v -> {
            aimAssist = !aimAssist;
            aimButton.setText("AIM ASSIST: " + (aimAssist ? "LIGADO" : "DESLIGADO"));
            aimStatus.setText(aimAssist ? "Treino: alvo de cabeça destacado" : "Treino: mira manual");
            trainingView.setAimAssist(aimAssist);
        });
        page.addView(aimButton);
        page.addView(aimStatus);

        Button lineButton = makeButton("ESP LINES: LIGADO");
        TextView lineStatus = status("Linhas de treino visíveis");
        lineButton.setOnClickListener(v -> {
            lines = !lines;
            lineButton.setText("ESP LINES: " + (lines ? "LIGADO" : "DESLIGADO"));
            lineStatus.setText(lines ? "Linhas de treino visíveis" : "Linhas de treino ocultas");
            trainingView.setLines(lines);
        });
        page.addView(lineButton);
        page.addView(lineStatus);

        trainingView = new TrainingView(this);
        page.addView(trainingView, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f));

        Button reset = makeButton("REINICIAR TREINO");
        reset.setOnClickListener(v -> trainingView.resetTargets());
        page.addView(reset);

        TextView footer = new TextView(this);
        footer.setText("Treino local. Sem integração, leitura de memória ou automação do jogo.");
        footer.setTextColor(Color.GRAY);
        footer.setTextSize(10);
        footer.setPadding(0, dp(10), 0, 0);
        page.addView(footer);
        setContentView(page);
    }

    private TextView status(String value) {
        TextView t = new TextView(this);
        t.setText(value);
        t.setTextColor(Color.CYAN);
        t.setPadding(0, dp(4), 0, dp(10));
        return t;
    }

    private Button makeButton(String text) {
        Button b = new Button(this);
        b.setText(text);
        b.setTextColor(Color.WHITE);
        b.setAllCaps(false);
        b.setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.rgb(92, 45, 160)));
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1, dp(50));
        p.bottomMargin = dp(5);
        b.setLayoutParams(p);
        return b;
    }
    private int dp(float v) { return (int)(v * getResources().getDisplayMetrics().density + .5f); }

    static class TrainingView extends View {
        private final Paint p = new Paint(3);
        private boolean aim = false, showLines = true;
        private final float[][] targets = {{.25f,.35f},{.72f,.28f},{.58f,.68f}};
        private int selected = 0;
        TrainingView(Context c) { super(c); setLayerType(View.LAYER_TYPE_SOFTWARE, null); }
        void setAimAssist(boolean v) { aim=v; invalidate(); }
        void setLines(boolean v) { showLines=v; invalidate(); }
        void resetTargets() { selected=0; invalidate(); }

        @Override protected void onDraw(Canvas c) {
            super.onDraw(c);
            float w=getWidth(), h=getHeight();
            p.setColor(Color.rgb(20,24,38)); p.setStyle(Paint.Style.FILL);
            c.drawRoundRect(0,0,w,h,18,18,p);
            p.setColor(Color.rgb(42,48,68)); p.setStrokeWidth(1);
            for(int x=0;x<w;x+=dp(28)) c.drawLine(x,0,x,h,p);
            for(int y=0;y<h;y+=dp(28)) c.drawLine(0,y,w,y,p);

            float px=w*.5f, py=h*.88f;
            p.setColor(Color.WHITE); p.setStrokeWidth(dp(2));
            c.drawCircle(px,py,dp(7),p);
            p.setTextSize(dp(11)); c.drawText("VOCÊ",px-dp(13),py+dp(24),p);

            for(int i=0;i<targets.length;i++) {
                float tx=targets[i][0]*w, ty=targets[i][1]*h;
                if(showLines) {
                    p.setColor(i==selected && aim ? Color.YELLOW : Color.rgb(0,220,190));
                    p.setStrokeWidth(dp(1.8f));
                    c.drawLine(px,py,tx,ty+dp(18),p);
                }
                p.setColor(i==selected && aim ? Color.YELLOW : Color.rgb(255,90,125));
                p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(dp(2.5f));
                c.drawCircle(tx,ty,dp(13),p);
                p.setStyle(Paint.Style.FILL);
                c.drawCircle(tx,ty,dp(4),p);
                p.setColor(Color.WHITE); p.setTextSize(dp(10));
                c.drawText("ALVO "+(i+1),tx-dp(18),ty+dp(30),p);
                p.setColor(i==selected && aim ? Color.YELLOW : Color.CYAN);
                p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(dp(1.5f));
                c.drawCircle(tx,ty-dp(10),dp(5),p);
                p.setStyle(Paint.Style.FILL);
            }
            p.setColor(Color.WHITE); p.setTextSize(dp(12));
            c.drawText(aim ? "FOCO DE TREINO: CABEÇA" : "TOQUE EM UM ALVO PARA SELECIONAR", dp(12), h-dp(14), p);
        }
        @Override public boolean onTouchEvent(MotionEvent e) {
            if(e.getAction()==MotionEvent.ACTION_DOWN) {
                float w=getWidth(),h=getHeight(), best=Float.MAX_VALUE;
                for(int i=0;i<targets.length;i++) {
                    float dx=e.getX()-targets[i][0]*w, dy=e.getY()-targets[i][1]*h;
                    float d=dx*dx+dy*dy;
                    if(d<best) { best=d; selected=i; }
                }
                invalidate(); return true;
            }
            return true;
        }
        private int dp(float v) { return (int)(v * getResources().getDisplayMetrics().density + .5f); }
    }
}
