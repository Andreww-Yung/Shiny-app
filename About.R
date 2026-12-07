about_tab <- function() {
  tabPanel(
    title = "About",
    br(),
    HTML('
      <div style="max-width: 820px; line-height: 1.6; color: #1f2937;">
      
        <h2 style="margin-top: 5px; color: #081d58;">About Ottawa Speed Camera Data Set</h2>
        <p>
          This Shiny application explores 60 different automated speed enforcement cameras across Ottawa from 
          July 2020 to November 2025. Each data point is collected from one month of camera observations.
        </p>

        <h3 style="color: #081d58;">Definitions and Plot Analysis</h3>
        <ul>
          <li><strong>Average Speed (km/h) (AvgSpeed):</strong> Mean recorded vehicle speed for the the month.</li>
            <ul> 
              From the average speed plot we can see that there was a steady decrease in average speed overtime, the average 
              speed in 2020 was roughly 47km/h and in Novmeber 2025 it was at about 38km/h. Although there appears to be more
              speed cameras installed in lower speed limit zones which brings down the average, you use the show location 
              option to see that each individual location is also trending downwards. 
            </ul>
          <li style = "margin-top: 10px"><strong>85th Percentile Speed (Pct85th):</strong> Speed at or below which 85% of observed vehicles travel.</li>
            <ul> 
               Like the average speed plot this also shows a steady downward trend which is expected.
            </ul>
          <li style = "margin-top: 10px"><strong>Compliance (%) (PctCompliance):</strong> Percentage of observed vehicles traveling at or below the posted speed limit.</li>
            <ul> 
             The compliance plot is where you can see actual change negating the increase of speed cameras in lower speed
             limit zones. At the start you can see that the average compliance was at almost 50% and as time went on there
             was a steady increase plateauing around 90% which is a very large increase.
            </ul>
          <li style = "margin-top: 10px"><strong>High-End Speeders (%) (PctHighEndSpeeders):</strong> Percentage of vehicles exceeding the speed limit by 15km/h or more.</li>
            <ul> 
              From this plot you can see that on average the number of very fast drivers have also decreased, in 2020 over 5%
              of drivers were exceeding the speed limit by 15km/h or more, meanwhile in 2026 it was well below 1%, although 
              there are still some outliers well above the average.
            </ul>
        </ul>
        
        <h2 style="margin-top: 5px; color: #081d58;">Andrew Yung</h2>
          <p> 
            I am a 4th-year standing Data Science student at Carleton University, expected to graduate in
            Winter 2028. My background includes regression analysis, survey sampling, ANOVA and statistical 
            computing techniques such as PRNs, bootstrapping and numerical optimization methods, along with experience in R, 
            Python, SQL, C, C++, Java, and web development.
          </p>
          <ul>
              <a href="https://github.com/Andreww-Yung" target="_blank" style="color: #081d58;">GitHub</a> |
              <a href="https://www.linkedin.com/in/andrew-yung1/" target="_blank" style="color: #081d58;">LinkedIn</a>
            </li>
          </ul>
      </div>
    ')
  )
}